import Foundation

struct WeatherData {
    let location: String
    let condition: String
    let conditionCode: String
    let temperature: String
    let feelsLike: String
    let humidity: String
    let windSpeed: String
    let windDirection: String
    let pressure: String
    let visibility: String
    let uvIndex: String
    let precipitation: String
    let forecast: [DayForecast]
    let lastUpdated: Date
    let sunrise: String
    let sunset: String
    let rawText: String  // Add rawText field for debugging
    var airQuality: AirQuality?  // Optional air quality data
}

struct DayForecast {
    let date: String
    let condition: String
    let tempMin: String
    let tempMax: String
    let precipitation: String
    let humidity: String
}

// JSON Response structures for wttr.in API
struct WeatherAPIResponse: Codable {
    let current_condition: [CurrentCondition]
    let nearest_area: [NearestArea]
    let weather: [WeatherForecast]
}

struct CurrentCondition: Codable {
    let temp_C: String
    let temp_F: String
    let FeelsLikeC: String
    let FeelsLikeF: String
    let humidity: String
    let pressure: String
    let windspeedKmph: String
    let winddir16Point: String
    let weatherDesc: [WeatherDescription]
    let weatherCode: String
    let uvIndex: String
    let visibility: String
    let precipMM: String
    let cloudcover: String
    let observation_time: String
}

struct WeatherDescription: Codable {
    let value: String
}

struct NearestArea: Codable {
    let areaName: [AreaName]
    let country: [Country]
    let region: [Region]?
}

struct AreaName: Codable {
    let value: String
}

struct Country: Codable {
    let value: String
}

struct Region: Codable {
    let value: String
}

struct WeatherForecast: Codable {
    let date: String
    let maxtempC: String
    let mintempC: String
    let avgtempC: String
    let hourly: [HourlyWeather]
    let astronomy: [Astronomy]
}

struct HourlyWeather: Codable {
    let time: String
    let tempC: String
    let humidity: String
    let precipMM: String
    let weatherDesc: [WeatherDescription]
    let weatherCode: String
    let windspeedKmph: String
}

struct Astronomy: Codable {
    let sunrise: String
    let sunset: String
    let moonrise: String
    let moonset: String
}

extension WeatherData {
    // Parse weather data from wttr.in JSON response
    static func parseJSON(from data: Data, location: String) throws -> WeatherData {
        let decoder = JSONDecoder()
        let response = try decoder.decode(WeatherAPIResponse.self, from: data)
        
        guard let current = response.current_condition.first,
              let todayWeather = response.weather.first,
              let astronomy = todayWeather.astronomy.first else {
            throw WeatherError.invalidData
        }
        
        // Get weather description in Chinese if available
        let condition = current.weatherDesc.first?.value ?? "Unknown"
        let conditionCode = current.weatherCode
        
        // Parse forecast for next 3 days
        let forecast = response.weather.prefix(3).enumerated().compactMap { index, day -> DayForecast? in
            guard let avgHumidity = day.hourly.first?.humidity,
                  let avgPrecip = day.hourly.first?.precipMM,
                  let weatherDesc = day.hourly.first?.weatherDesc.first?.value else {
                return nil
            }
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let date = dateFormatter.date(from: day.date) ?? Date()
            dateFormatter.dateFormat = "MM/dd"
            let dateString = dateFormatter.string(from: date)
            
            return DayForecast(
                date: dateString,
                condition: weatherDesc,
                tempMin: day.mintempC + "°C",
                tempMax: day.maxtempC + "°C",
                precipitation: avgPrecip + "mm",
                humidity: avgHumidity + "%"
            )
        }
        
        return WeatherData(
            location: location,
            condition: translateCondition(condition),
            conditionCode: conditionCode,
            temperature: current.temp_C + "°C",
            feelsLike: current.FeelsLikeC + "°C",
            humidity: current.humidity + "%",
            windSpeed: current.windspeedKmph + " km/h",
            windDirection: translateWindDirection(current.winddir16Point),
            pressure: current.pressure + " mb",
            visibility: current.visibility + " km",
            uvIndex: current.uvIndex,
            precipitation: current.precipMM + " mm",
            forecast: forecast,
            lastUpdated: Date(),
            sunrise: astronomy.sunrise,
            sunset: astronomy.sunset,
            rawText: String(data: data, encoding: .utf8) ?? "",
            airQuality: nil  // Will be fetched separately
        )
    }
    
    // Translate weather conditions to Chinese
    private static func translateCondition(_ condition: String) -> String {
        let translations: [String: String] = [
            "Clear": "晴",
            "Sunny": "晴",
            "Partly cloudy": "多云",
            "Cloudy": "阴",
            "Overcast": "阴",
            "Mist": "薄雾",
            "Fog": "雾",
            "Light rain": "小雨",
            "Moderate rain": "中雨",
            "Heavy rain": "大雨",
            "Light snow": "小雪",
            "Moderate snow": "中雪",
            "Heavy snow": "大雪",
            "Thunderstorm": "雷暴",
            "Thunder": "雷阵雨"
        ]
        
        for (eng, chn) in translations {
            if condition.lowercased().contains(eng.lowercased()) {
                return chn
            }
        }
        return condition
    }
    
    // Translate wind direction to Chinese
    private static func translateWindDirection(_ direction: String) -> String {
        let translations: [String: String] = [
            "N": "北风",
            "NNE": "东北偏北",
            "NE": "东北风",
            "ENE": "东北偏东",
            "E": "东风",
            "ESE": "东南偏东",
            "SE": "东南风",
            "SSE": "东南偏南",
            "S": "南风",
            "SSW": "西南偏南",
            "SW": "西南风",
            "WSW": "西南偏西",
            "W": "西风",
            "WNW": "西北偏西",
            "NW": "西北风",
            "NNW": "西北偏北"
        ]
        return translations[direction] ?? direction
    }
    
    // Parse weather data from wttr.in text response (fallback)
    static func parse(from text: String, location: String) -> WeatherData {
        let lines = text.split(separator: "\n").map(String.init)
        
        // Basic parsing - wttr.in returns formatted text
        // This is a simplified parser - you may need to adjust based on actual response format
        var temperature = ""
        var condition = ""
        var humidity = ""
        var windSpeed = ""
        let feelsLike = ""
        let forecast: [DayForecast] = []
        
        // Parse current conditions (usually in first few lines)
        for line in lines.prefix(10) {
            if line.contains("°C") || line.contains("°F") {
                // Extract temperature using range search
                if let range = line.range(of: "-?\\d+\\s*°[CF]", options: .regularExpression) {
                    let tempStr = String(line[range])
                    if let numberRange = tempStr.range(of: "-?\\d+", options: .regularExpression) {
                        temperature = String(tempStr[numberRange]) + "°C"
                    }
                }
            }
            if line.contains("Humidity:") {
                if let range = line.range(of: "\\d+%", options: .regularExpression) {
                    humidity = String(line[range])
                }
            }
            if line.contains("Wind:") {
                if let range = line.range(of: "\\d+\\.?\\d*\\s*km/h", options: .regularExpression) {
                    windSpeed = String(line[range])
                }
            }
        }
        
        // Extract condition from text
        let conditions = ["Clear", "Cloudy", "Rain", "Snow", "Thunderstorm", "Fog", "Sunny", "Partly cloudy", "Overcast"]
        for cond in conditions {
            if text.lowercased().contains(cond.lowercased()) {
                condition = cond
                break
            }
        }
        
        if condition.isEmpty {
            condition = "Unknown"
        }
        
        if temperature.isEmpty {
            temperature = "N/A"
        }
        
        return WeatherData(
            location: location,
            condition: condition,
            conditionCode: "",  // Not available in text format
            temperature: temperature,
            feelsLike: feelsLike.isEmpty ? temperature : feelsLike,
            humidity: humidity.isEmpty ? "N/A" : humidity,
            windSpeed: windSpeed.isEmpty ? "N/A" : windSpeed,
            windDirection: "N/A",
            pressure: "N/A",
            visibility: "N/A",
            uvIndex: "N/A",
            precipitation: "N/A",
            forecast: forecast,
            lastUpdated: Date(),
            sunrise: "N/A",
            sunset: "N/A",
            rawText: text,
            airQuality: nil  // Will be fetched separately
        )
    }
}
