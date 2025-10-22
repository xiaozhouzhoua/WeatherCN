import Foundation

struct AirQuality {
    let aqi: Int                    // 空气质量指数
    let level: AirQualityLevel      // 空气质量等级
    let primaryPollutant: String    // 主要污染物
    let pm25: Double                // PM2.5浓度 (μg/m³)
    let pm10: Double                // PM10浓度 (μg/m³)
    let o3: Double                  // 臭氧 (μg/m³)
    let no2: Double                 // 二氧化氮 (μg/m³)
    let so2: Double                 // 二氧化硫 (μg/m³)
    let co: Double                  // 一氧化碳 (mg/m³)
    let lastUpdated: Date
    let healthAdvice: String        // 健康建议
}

enum AirQualityLevel: String, CaseIterable {
    case excellent = "优"
    case good = "良"
    case lightlyPolluted = "轻度污染"
    case moderatelyPolluted = "中度污染"
    case heavilyPolluted = "重度污染"
    case severelyPolluted = "严重污染"
    
    var color: String {
        switch self {
        case .excellent:
            return "#00e400"  // 绿色
        case .good:
            return "#ffff00"  // 黄色
        case .lightlyPolluted:
            return "#ff7e00"  // 橙色
        case .moderatelyPolluted:
            return "#ff0000"  // 红色
        case .heavilyPolluted:
            return "#8f3f97"  // 紫色
        case .severelyPolluted:
            return "#7e0023"  // 褐红色
        }
    }
    
    var description: String {
        switch self {
        case .excellent:
            return "空气质量令人满意，基本无空气污染"
        case .good:
            return "空气质量可接受，某些污染物可能对极少数异常敏感人群健康有较弱影响"
        case .lightlyPolluted:
            return "易感人群症状有轻度加剧，健康人群出现刺激症状"
        case .moderatelyPolluted:
            return "进一步加剧易感人群症状，可能对健康人群心脏、呼吸系统有影响"
        case .heavilyPolluted:
            return "心脏病和肺病患者症状显著加剧，运动耐受力降低，健康人群普遍出现症状"
        case .severelyPolluted:
            return "健康人群运动耐受力降低，有明显强烈症状，提前出现某些疾病"
        }
    }
    
    var healthAdvice: String {
        switch self {
        case .excellent:
            return "各类人群可正常活动"
        case .good:
            return "极少数异常敏感人群应减少户外活动"
        case .lightlyPolluted:
            return "儿童、老年人及心脏病、呼吸系统疾病患者应减少长时间、高强度的户外锻炼"
        case .moderatelyPolluted:
            return "儿童、老年人及心脏病、呼吸系统疾病患者避免长时间、高强度的户外锻炼，一般人群适量减少户外运动"
        case .heavilyPolluted:
            return "儿童、老年人及心脏病、肺病患者应停留在室内，停止户外运动，一般人群减少户外运动"
        case .severelyPolluted:
            return "儿童、老年人和病人应停留在室内，避免体力消耗，一般人群避免户外活动"
        }
    }
    
    static func fromAQI(_ aqi: Int) -> AirQualityLevel {
        switch aqi {
        case 0...50:
            return .excellent
        case 51...100:
            return .good
        case 101...150:
            return .lightlyPolluted
        case 151...200:
            return .moderatelyPolluted
        case 201...300:
            return .heavilyPolluted
        default:
            return .severelyPolluted
        }
    }
}

// Open-Meteo Air Quality API Response
struct AirQualityAPIResponse: Codable {
    let latitude: Double
    let longitude: Double
    let generationtime_ms: Double
    let utc_offset_seconds: Int
    let timezone: String
    let timezone_abbreviation: String
    let hourly_units: HourlyUnits
    let hourly: HourlyData
    let current: CurrentAirQuality?
    
    struct HourlyUnits: Codable {
        let time: String
        let pm10: String
        let pm2_5: String
        let carbon_monoxide: String
        let nitrogen_dioxide: String
        let sulphur_dioxide: String
        let ozone: String
        let us_aqi: String
    }
    
    struct HourlyData: Codable {
        let time: [String]
        let pm10: [Double?]
        let pm2_5: [Double?]
        let carbon_monoxide: [Double?]
        let nitrogen_dioxide: [Double?]
        let sulphur_dioxide: [Double?]
        let ozone: [Double?]
        let us_aqi: [Int?]
    }
    
    struct CurrentAirQuality: Codable {
        let time: String
        let interval: Int
        let pm10: Double?
        let pm2_5: Double?
        let carbon_monoxide: Double?
        let nitrogen_dioxide: Double?
        let sulphur_dioxide: Double?
        let ozone: Double?
        let us_aqi: Int?
        let european_aqi: Int?
    }
}

// City coordinates for air quality API
extension City {
    var coordinates: (latitude: Double, longitude: Double)? {
        // Add coordinates for major cities
        // These are approximate city center coordinates
        switch nameEn.lowercased() {
        // 广东地区
        case "guangzhou":
            return (23.1291, 113.2644)
        case "shenzhen":
            return (22.5431, 114.0579)
        case "dongguan":
            return (23.0218, 113.7518)
        case "zhuhai":
            return (22.2710, 113.5767)
            
        // 直辖市
        case "beijing":
            return (39.9042, 116.4074)
        case "shanghai":
            return (31.2304, 121.4737)
        case "tianjin":
            return (39.1235, 117.2009)
        case "chongqing":
            return (29.5630, 106.5516)
            
        // 省会城市
        case "chengdu":
            return (30.5728, 104.0668)
        case "hangzhou":
            return (30.2741, 120.1551)
        case "wuhan":
            return (30.5928, 114.3055)
        case "xi'an", "xian":
            return (34.3416, 108.9398)
        case "nanjing":
            return (32.0603, 118.7969)
        case "changsha":
            return (28.2278, 112.9388)
        case "zhengzhou":
            return (34.7466, 113.6253)
        case "jinan":
            return (36.6512, 117.1201)
        case "shenyang":
            return (41.8057, 123.4315)
        case "harbin":
            return (45.8038, 126.5350)
        case "changchun":
            return (43.8171, 125.3235)
        case "taiyuan":
            return (37.8706, 112.5489)
        case "shijiazhuang":
            return (38.0428, 114.5149)
        case "hefei":
            return (31.8206, 117.2290)
        case "fuzhou":
            return (26.0745, 119.2965)
        case "nanchang":
            return (28.6829, 115.8579)
        case "kunming":
            return (25.0389, 102.7183)
        case "guiyang":
            return (26.6470, 106.6302)
        case "nanning":
            return (22.8170, 108.3665)
        case "haikou":
            return (20.0200, 110.3493)
        case "lanzhou":
            return (36.0611, 103.8343)
        case "xining":
            return (36.6171, 101.7782)
        case "yinchuan":
            return (38.4680, 106.2731)
        case "urumqi":
            return (43.8256, 87.6168)
        case "hohhot":
            return (40.8414, 111.7510)
        case "lhasa":
            return (29.6540, 91.1170)
            
        // 热门旅游城市
        case "suzhou":
            return (31.2989, 120.5853)
        case "xiamen":
            return (24.4798, 118.0894)
        case "qingdao":
            return (36.0671, 120.3826)
        case "dalian":
            return (38.9140, 121.6147)
        case "ningbo":
            return (29.8683, 121.5440)
        case "wuxi":
            return (31.5688, 120.2886)
        case "sanya":
            return (18.2533, 109.5118)
            
        default:
            return nil
        }
    }
}

extension AirQuality {
    // Parse air quality data from Open-Meteo API response
    static func parse(from data: Data, city: String) throws -> AirQuality {
        let decoder = JSONDecoder()
        let response = try decoder.decode(AirQualityAPIResponse.self, from: data)
        
        // Get the most recent hourly data
        guard let hourlyData = response.hourly.time.indices.last,
              let aqi = response.hourly.us_aqi[hourlyData] else {
            throw WeatherError.invalidData
        }
        
        let pm25 = response.hourly.pm2_5[hourlyData] ?? 0
        let pm10 = response.hourly.pm10[hourlyData] ?? 0
        let o3 = response.hourly.ozone[hourlyData] ?? 0
        let no2 = response.hourly.nitrogen_dioxide[hourlyData] ?? 0
        let so2 = response.hourly.sulphur_dioxide[hourlyData] ?? 0
        let co = (response.hourly.carbon_monoxide[hourlyData] ?? 0) / 1000 // Convert to mg/m³
        
        // Determine primary pollutant
        var primaryPollutant = "PM2.5"
        var maxValue = pm25
        
        if pm10 > maxValue {
            primaryPollutant = "PM10"
            maxValue = pm10
        }
        if o3 > maxValue {
            primaryPollutant = "O₃"
            maxValue = o3
        }
        if no2 > maxValue {
            primaryPollutant = "NO₂"
        }
        
        let level = AirQualityLevel.fromAQI(aqi)
        
        return AirQuality(
            aqi: aqi,
            level: level,
            primaryPollutant: primaryPollutant,
            pm25: pm25,
            pm10: pm10,
            o3: o3,
            no2: no2,
            so2: so2,
            co: co,
            lastUpdated: Date(),
            healthAdvice: level.healthAdvice
        )
    }
}
