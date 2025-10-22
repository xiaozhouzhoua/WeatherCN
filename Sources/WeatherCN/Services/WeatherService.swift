import Foundation

@MainActor
class WeatherService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let baseURL = "https://wttr.in/"
    private let cache = NSCache<NSString, CachedWeather>()
    private let maxRetries = 3
    private let retryDelay: UInt64 = 1_000_000_000 // 1 second in nanoseconds
    private let networkManager = NetworkManager.shared
    private let requestQueue = RequestQueueManager.shared
    private let airQualityService = AirQualityService()
    
    // Configure session with timeout
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10.0  // 10 seconds timeout
        config.timeoutIntervalForResource = 15.0 // 15 seconds total timeout
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }()
    
    func getWeather(for city: City) async throws -> WeatherData {
        // Check network connectivity first
        guard networkManager.isConnected else {
            // Try to return cached data if available
            let cacheKey = NSString(string: city.nameEn)
            if let cached = cache.object(forKey: cacheKey) {
                return cached.data
            }
            throw WeatherError.networkError
        }
        
        // Check cache first (10 minutes cache for successful requests)
        let cacheKey = NSString(string: city.nameEn)
        if let cached = cache.object(forKey: cacheKey) {
            let cacheAge = Date().timeIntervalSince(cached.date)
            // Dynamic cache duration based on time of day and connection type
            let cacheDuration: TimeInterval = getCacheDuration()
            if cacheAge < cacheDuration {
                return cached.data
            }
        }
        
        // Check rate limiting
        let endpoint = "weather/\(city.nameEn)"
        guard requestQueue.canMakeRequest(for: endpoint) else {
            // If rate limited, return cached data if available
            if let cached = cache.object(forKey: cacheKey) {
                return cached.data
            }
            throw WeatherError.rateLimited
        }
        
        // Record the request
        requestQueue.recordRequest(for: endpoint)
        
        // Try JSON format first, fallback to text if needed
        do {
            var weatherData = try await getWeatherJSON(for: city)
            
            // Fetch air quality data concurrently
            do {
                let airQuality = try await airQualityService.getAirQuality(for: city)
                weatherData.airQuality = airQuality
            } catch {
                // Air quality fetch failed, but we can still return weather data
                print("Failed to fetch air quality: \(error)")
            }
            
            return weatherData
        } catch {
            print("JSON parsing failed, falling back to text format: \(error)")
            var weatherData = try await getWeatherText(for: city)
            
            // Try to fetch air quality even for text format
            do {
                let airQuality = try await airQualityService.getAirQuality(for: city)
                weatherData.airQuality = airQuality
            } catch {
                print("Failed to fetch air quality: \(error)")
            }
            
            return weatherData
        }
    }
    
    private func getWeatherJSON(for city: City) async throws -> WeatherData {
        // Build URL with JSON format
        let urlString = "\(baseURL)\(city.nameEn)?format=j1&lang=zh-cn"
        
        guard let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? urlString) else {
            throw WeatherError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("WeatherCN/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        // Retry logic with exponential backoff
        var lastError: Error?
        for attempt in 0..<maxRetries {
            do {
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw WeatherError.serverError
                }
                
                // Handle different HTTP status codes
                switch httpResponse.statusCode {
                case 200:
                    let weatherData = try WeatherData.parseJSON(from: data, location: city.name)
                    
                    // Cache the successful result
                    let cached = CachedWeather(data: weatherData, date: Date())
                    cache.setObject(cached, forKey: NSString(string: city.nameEn))
                    
                    return weatherData
                    
                case 429:
                    throw WeatherError.rateLimited
                    
                case 500...599:
                    throw WeatherError.serverError
                    
                default:
                    throw WeatherError.httpError(statusCode: httpResponse.statusCode)
                }
                
            } catch {
                lastError = error
                
                // Don't retry for client errors (400-499 except 429)
                if let weatherError = error as? WeatherError {
                    switch weatherError {
                    case .httpError(let code) where (400..<500).contains(code) && code != 429:
                        throw error
                    default:
                        break
                    }
                }
                
                // Wait before retrying (exponential backoff)
                if attempt < maxRetries - 1 {
                    let delay = retryDelay * UInt64(pow(2.0, Double(attempt)))
                    try await Task.sleep(nanoseconds: delay)
                }
            }
        }
        
        throw lastError ?? WeatherError.networkError
    }
    
    private func getWeatherText(for city: City) async throws -> WeatherData {
        // Fallback to text format
        let urlString = "\(baseURL)\(city.nameEn)?lang=zh-cn&m"
        
        guard let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? urlString) else {
            throw WeatherError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("curl", forHTTPHeaderField: "User-Agent")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw WeatherError.serverError
        }
        
        guard let text = String(data: data, encoding: .utf8) else {
            throw WeatherError.invalidData
        }
        
        let weatherData = WeatherData.parse(from: text, location: city.name)
        
        // Cache the result with shorter duration for text-parsed data
        let cached = CachedWeather(data: weatherData, date: Date())
        let cacheKey = NSString(string: city.nameEn)
        cache.setObject(cached, forKey: cacheKey)
        
        return weatherData
    }
    
    // Dynamic cache duration based on time of day and network type
    private func getCacheDuration() -> TimeInterval {
        let hour = Calendar.current.component(.hour, from: Date())
        var baseDuration: TimeInterval
        
        switch hour {
        case 6...9, 16...19:
            // Peak hours (morning/evening commute): shorter cache
            baseDuration = 300 // 5 minutes
        case 22...23, 0...5:
            // Night hours: longer cache
            baseDuration = 1800 // 30 minutes
        default:
            // Regular hours
            baseDuration = 600 // 10 minutes
        }
        
        // Adjust based on connection type
        switch networkManager.connectionType {
        case .cellular:
            // On cellular, use longer cache to save data
            return baseDuration * 2
        case .wifi, .ethernet:
            // On WiFi/Ethernet, use standard cache
            return baseDuration
        case .unknown, .unavailable:
            // When connection is unknown or unavailable, use longer cache
            return baseDuration * 3
        }
    }
    
    // Batch fetch for multiple cities (concurrent)
    func getWeatherForCities(_ cities: [City]) async -> [City: Result<WeatherData, Error>] {
        await withTaskGroup(of: (City, Result<WeatherData, Error>).self) { group in
            for city in cities {
                group.addTask {
                    do {
                        let weather = try await self.getWeather(for: city)
                        return (city, .success(weather))
                    } catch {
                        return (city, .failure(error))
                    }
                }
            }
            
            var results = [City: Result<WeatherData, Error>]()
            for await (city, result) in group {
                results[city] = result
            }
            return results
        }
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

class CachedWeather {
    let data: WeatherData
    let date: Date
    
    init(data: WeatherData, date: Date) {
        self.data = data
        self.date = date
    }
}

enum WeatherError: LocalizedError {
    case invalidURL
    case serverError
    case invalidData
    case networkError
    case rateLimited
    case httpError(statusCode: Int)
    case timeout
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .serverError:
            return "服务器错误"
        case .invalidData:
            return "数据解析错误"
        case .networkError:
            return "网络连接失败"
        case .rateLimited:
            return "请求过于频繁，请稍后重试"
        case .httpError(let code):
            return "HTTP错误: \(code)"
        case .timeout:
            return "请求超时"
        }
    }
}
