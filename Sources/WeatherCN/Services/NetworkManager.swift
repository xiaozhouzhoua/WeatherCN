import Foundation
import Network

@MainActor
class NetworkManager: ObservableObject {
    static let shared = NetworkManager()
    
    @Published var isConnected = true
    @Published var connectionType: ConnectionType = .unknown
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    
    enum ConnectionType {
        case wifi
        case cellular
        case ethernet
        case unknown
        case unavailable
    }
    
    private init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                self.isConnected = path.status == .satisfied
                self.connectionType = self.getConnectionType(from: path)
                
                // Log network changes for debugging
                print("Network status: \(self.isConnected ? "Connected" : "Disconnected")")
                print("Connection type: \(self.connectionType)")
            }
        }
        
        monitor.start(queue: queue)
    }
    
    private func getConnectionType(from path: NWPath) -> ConnectionType {
        if path.status != .satisfied {
            return .unavailable
        }
        
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        } else {
            return .unknown
        }
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
    
    deinit {
        monitor.cancel()
    }
}

// Enhanced cache manager with size limits
class CacheManager {
    static let shared = CacheManager()
    
    private let cache = NSCache<NSString, CachedData>()
    private let userDefaults = UserDefaults.standard
    private let cacheKey = "WeatherCacheMetadata"
    
    // Maximum cache size in items
    private let maxCacheItems = 50
    // Maximum age for cache in seconds
    private let maxCacheAge: TimeInterval = 3600 // 1 hour
    
    init() {
        cache.countLimit = maxCacheItems
        cache.totalCostLimit = 10 * 1024 * 1024 // 10MB
        
        // Clean old cache on init
        cleanOldCache()
    }
    
    func store(_ data: Data, for key: String, cost: Int = 1) {
        let cached = CachedData(data: data, timestamp: Date())
        cache.setObject(cached, forKey: NSString(string: key), cost: cost)
        
        // Store metadata for persistence
        var metadata = getCacheMetadata()
        metadata[key] = Date()
        saveCacheMetadata(metadata)
    }
    
    func retrieve(for key: String) -> Data? {
        guard let cached = cache.object(forKey: NSString(string: key)) else {
            return nil
        }
        
        // Check if cache is still valid
        if Date().timeIntervalSince(cached.timestamp) > maxCacheAge {
            cache.removeObject(forKey: NSString(string: key))
            return nil
        }
        
        return cached.data
    }
    
    func remove(for key: String) {
        cache.removeObject(forKey: NSString(string: key))
        
        var metadata = getCacheMetadata()
        metadata.removeValue(forKey: key)
        saveCacheMetadata(metadata)
    }
    
    func removeAll() {
        cache.removeAllObjects()
        userDefaults.removeObject(forKey: cacheKey)
    }
    
    private func cleanOldCache() {
        let metadata = getCacheMetadata()
        let now = Date()
        
        for (key, timestamp) in metadata {
            if now.timeIntervalSince(timestamp) > maxCacheAge {
                cache.removeObject(forKey: NSString(string: key))
            }
        }
        
        // Update metadata
        let validKeys = metadata.filter { now.timeIntervalSince($0.value) <= maxCacheAge }
        saveCacheMetadata(validKeys)
    }
    
    private func getCacheMetadata() -> [String: Date] {
        return userDefaults.object(forKey: cacheKey) as? [String: Date] ?? [:]
    }
    
    private func saveCacheMetadata(_ metadata: [String: Date]) {
        userDefaults.set(metadata, forKey: cacheKey)
    }
}

private class CachedData {
    let data: Data
    let timestamp: Date
    
    init(data: Data, timestamp: Date) {
        self.data = data
        self.timestamp = timestamp
    }
}

// Request queue manager for rate limiting
class RequestQueueManager {
    static let shared = RequestQueueManager()
    
    private var requestTimestamps: [String: [Date]] = [:]
    private let queue = DispatchQueue(label: "com.weathercn.requestqueue", attributes: .concurrent)
    
    // Rate limiting: max 10 requests per minute per endpoint
    private let maxRequestsPerMinute = 10
    private let timeWindow: TimeInterval = 60
    
    func canMakeRequest(for endpoint: String) -> Bool {
        queue.sync {
            let now = Date()
            var timestamps = requestTimestamps[endpoint] ?? []
            
            // Remove old timestamps outside the time window
            timestamps = timestamps.filter { now.timeIntervalSince($0) < timeWindow }
            
            // Check if we're within the rate limit
            return timestamps.count < maxRequestsPerMinute
        }
    }
    
    func recordRequest(for endpoint: String) {
        queue.async(flags: .barrier) {
            var timestamps = self.requestTimestamps[endpoint] ?? []
            timestamps.append(Date())
            
            // Keep only recent timestamps
            let now = Date()
            timestamps = timestamps.filter { now.timeIntervalSince($0) < self.timeWindow }
            
            self.requestTimestamps[endpoint] = timestamps
        }
    }
    
    func getRemainingRequests(for endpoint: String) -> Int {
        queue.sync {
            let now = Date()
            var timestamps = requestTimestamps[endpoint] ?? []
            timestamps = timestamps.filter { now.timeIntervalSince($0) < timeWindow }
            return max(0, maxRequestsPerMinute - timestamps.count)
        }
    }
    
    func getNextAvailableTime(for endpoint: String) -> Date? {
        queue.sync {
            let now = Date()
            var timestamps = requestTimestamps[endpoint] ?? []
            timestamps = timestamps.filter { now.timeIntervalSince($0) < timeWindow }
            
            if timestamps.count < maxRequestsPerMinute {
                return nil // Can make request now
            }
            
            // Find the oldest timestamp and calculate when it will expire
            guard let oldestTimestamp = timestamps.first else {
                return nil
            }
            
            return oldestTimestamp.addingTimeInterval(timeWindow)
        }
    }
}
