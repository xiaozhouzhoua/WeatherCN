import Foundation

@MainActor
class AirQualityService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let baseURL = "https://air-quality-api.open-meteo.com/v1/air-quality"
    private let cache = NSCache<NSString, CachedAirQuality>()
    private let networkManager = NetworkManager.shared
    private let requestQueue = RequestQueueManager.shared
    
    // Configure session with timeout
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10.0
        config.timeoutIntervalForResource = 15.0
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()
    
    func getAirQuality(for city: City) async throws -> AirQuality {
        // Get city coordinates
        guard let coordinates = city.coordinates else {
            // If coordinates not available, return default/estimated values
            throw AirQualityError.coordinatesNotAvailable
        }
        
        // Check cache first (30 minutes cache for air quality)
        let cacheKey = NSString(string: city.nameEn)
        if let cached = cache.object(forKey: cacheKey),
           Date().timeIntervalSince(cached.date) < 1800 { // 30 minutes
            return cached.data
        }
        
        // Check network connectivity
        guard networkManager.isConnected else {
            // Try to return cached data if available
            if let cached = cache.object(forKey: cacheKey) {
                return cached.data
            }
            throw WeatherError.networkError
        }
        
        // Check rate limiting
        let endpoint = "airquality/\(city.nameEn)"
        guard requestQueue.canMakeRequest(for: endpoint) else {
            // If rate limited, return cached data if available
            if let cached = cache.object(forKey: cacheKey) {
                return cached.data
            }
            throw WeatherError.rateLimited
        }
        
        // Record the request
        requestQueue.recordRequest(for: endpoint)
        
        // Build URL with parameters
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(coordinates.latitude)),
            URLQueryItem(name: "longitude", value: String(coordinates.longitude)),
            URLQueryItem(name: "hourly", value: "pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide,ozone,us_aqi"),
            URLQueryItem(name: "timezone", value: "Asia/Shanghai"),
            URLQueryItem(name: "forecast_days", value: "1")
        ]
        
        guard let url = components.url else {
            throw WeatherError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("WeatherCN/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        // Fetch data with retry logic
        var lastError: Error?
        for attempt in 0..<2 {
            do {
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw WeatherError.serverError
                }
                
                if httpResponse.statusCode == 200 {
                    let airQuality = try AirQuality.parse(from: data, city: city.name)
                    
                    // Cache the successful result
                    let cached = CachedAirQuality(data: airQuality, date: Date())
                    cache.setObject(cached, forKey: cacheKey)
                    
                    return airQuality
                } else {
                    throw WeatherError.httpError(statusCode: httpResponse.statusCode)
                }
                
            } catch {
                lastError = error
                
                // Wait before retrying
                if attempt < 1 {
                    try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                }
            }
        }
        
        throw lastError ?? WeatherError.networkError
    }
    
    // Get air quality for current location (using IP geolocation)
    func getAirQualityForCurrentLocation() async throws -> AirQuality {
        // First get approximate location from IP
        let locationURL = URL(string: "https://ipapi.co/json/")!
        let (locationData, _) = try await session.data(from: locationURL)
        
        struct IPLocation: Codable {
            let city: String
            let latitude: Double
            let longitude: Double
        }
        
        let location = try JSONDecoder().decode(IPLocation.self, from: locationData)
        
        // Override with actual coordinates from IP location
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(location.latitude)),
            URLQueryItem(name: "longitude", value: String(location.longitude)),
            URLQueryItem(name: "hourly", value: "pm10,pm2_5,carbon_monoxide,nitrogen_dioxide,sulphur_dioxide,ozone,us_aqi"),
            URLQueryItem(name: "timezone", value: "Asia/Shanghai"),
            URLQueryItem(name: "forecast_days", value: "1")
        ]
        
        guard let url = components.url else {
            throw WeatherError.invalidURL
        }
        
        let request = URLRequest(url: url)
        let (data, _) = try await session.data(for: request)
        
        return try AirQuality.parse(from: data, city: location.city)
    }
    
    // Clear cache for a specific city or all
    func clearCache(for city: City? = nil) {
        if let city = city {
            cache.removeObject(forKey: NSString(string: city.nameEn))
        } else {
            cache.removeAllObjects()
        }
    }
}

private class CachedAirQuality {
    let data: AirQuality
    let date: Date
    
    init(data: AirQuality, date: Date) {
        self.data = data
        self.date = date
    }
}

enum AirQualityError: LocalizedError {
    case coordinatesNotAvailable
    case locationNotFound
    
    var errorDescription: String? {
        switch self {
        case .coordinatesNotAvailable:
            return "该城市暂无空气质量数据"
        case .locationNotFound:
            return "无法获取当前位置"
        }
    }
}
