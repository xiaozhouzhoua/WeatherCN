import SwiftUI

struct WeatherDetailView: View {
    let city: City
    let weather: WeatherData
    let isFavorite: Bool
    let toggleFavorite: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header with city name and favorite button
                HStack {
                    VStack(alignment: .leading) {
                        Text(city.name)
                            .font(.largeTitle)
                            .bold()
                        Text(city.nameEn)
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: toggleFavorite) {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .font(.title2)
                            .foregroundColor(isFavorite ? .yellow : .secondary)
                    }
                    .buttonStyle(.plain)
                    .help(isFavorite ? "取消收藏" : "添加到收藏")
                }
                .padding()
                
                // Main weather card
                WeatherCard(weather: weather)
                
                // Air quality card
                AirQualityCard(airQuality: weather.airQuality)
                
                // Additional details
                WeatherDetailsGrid(weather: weather)
                
                // Raw text view (expandable)
                DisclosureGroup("详细信息") {
                    ScrollView {
                        Text(weather.rawText)
                            .font(.system(.body, design: .monospaced))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(NSColor.textBackgroundColor))
                            .cornerRadius(8)
                    }
                    .frame(maxHeight: 300)
                }
                .padding()
                
                // Last updated
                HStack {
                    Text("最后更新: \(weather.lastUpdated.formatted())")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}

struct WeatherCard: View {
    let weather: WeatherData
    
    var body: some View {
        VStack(spacing: 20) {
            // Weather icon and condition
            HStack {
                Image(systemName: weatherIcon(for: weather.condition))
                    .font(.system(size: 64))
                    .foregroundColor(.accentColor)
                
                VStack(alignment: .leading) {
                    Text(weather.condition)
                        .font(.title2)
                    Text(weather.temperature)
                        .font(.system(size: 48, weight: .thin))
                }
                
                Spacer()
            }
            .padding()
            
            // Key metrics
            HStack(spacing: 30) {
                WeatherMetric(
                    icon: "thermometer",
                    label: "体感温度",
                    value: weather.feelsLike
                )
                
                WeatherMetric(
                    icon: "humidity",
                    label: "湿度",
                    value: weather.humidity
                )
                
                WeatherMetric(
                    icon: "wind",
                    label: "风速",
                    value: weather.windSpeed
                )
            }
            .padding(.horizontal)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
    
    func weatherIcon(for condition: String) -> String {
        switch condition.lowercased() {
        case let c where c.contains("clear") || c.contains("sunny"):
            return "sun.max"
        case let c where c.contains("cloud"):
            return "cloud"
        case let c where c.contains("partly"):
            return "cloud.sun"
        case let c where c.contains("rain"):
            return "cloud.rain"
        case let c where c.contains("snow"):
            return "cloud.snow"
        case let c where c.contains("thunder"):
            return "cloud.bolt"
        case let c where c.contains("fog"):
            return "cloud.fog"
        default:
            return "cloud"
        }
    }
}

struct WeatherMetric: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
        }
    }
}

struct WeatherDetailsGrid: View {
    let weather: WeatherData
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 20) {
            DetailItem(label: "气压", value: weather.pressure, icon: "gauge")
            DetailItem(label: "能见度", value: weather.visibility, icon: "eye")
            DetailItem(label: "紫外线", value: weather.uvIndex, icon: "sun.max")
            DetailItem(label: "降水量", value: weather.precipitation, icon: "drop")
            DetailItem(label: "风向", value: weather.windDirection, icon: "location.north")
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct DetailItem: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
            VStack(alignment: .leading) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
