import SwiftUI

struct AirQualityCard: View {
    let airQuality: AirQuality?
    
    var body: some View {
        if let airQuality = airQuality {
            VStack(spacing: 16) {
                // Title
                HStack {
                    Image(systemName: "aqi.medium")
                        .font(.title2)
                    Text("空气质量")
                        .font(.title2)
                        .bold()
                    Spacer()
                }
                
                // Main AQI display
                HStack(spacing: 20) {
                    // AQI Number with color
                    VStack(spacing: 8) {
                        Text("\(airQuality.aqi)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(Color(hex: airQuality.level.color))
                        
                        Text("AQI")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                        .frame(height: 60)
                    
                    // Air Quality Level
                    VStack(alignment: .leading, spacing: 8) {
                        Text(airQuality.level.rawValue)
                            .font(.title3)
                            .bold()
                            .foregroundColor(Color(hex: airQuality.level.color))
                        
                        Text("主要污染物: \(airQuality.primaryPollutant)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(airQuality.level.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: airQuality.level.color).opacity(0.1))
                )
                
                // Health Advice
                HStack {
                    Image(systemName: "heart.text.square")
                        .foregroundColor(.orange)
                    Text(airQuality.healthAdvice)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Pollutant Details
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 15) {
                    PollutantItem(
                        name: "PM2.5",
                        value: String(format: "%.1f", airQuality.pm25),
                        unit: "μg/m³",
                        threshold: 75.0,
                        current: airQuality.pm25
                    )
                    
                    PollutantItem(
                        name: "PM10",
                        value: String(format: "%.1f", airQuality.pm10),
                        unit: "μg/m³",
                        threshold: 150.0,
                        current: airQuality.pm10
                    )
                    
                    PollutantItem(
                        name: "O₃",
                        value: String(format: "%.1f", airQuality.o3),
                        unit: "μg/m³",
                        threshold: 180.0,
                        current: airQuality.o3
                    )
                    
                    PollutantItem(
                        name: "NO₂",
                        value: String(format: "%.1f", airQuality.no2),
                        unit: "μg/m³",
                        threshold: 200.0,
                        current: airQuality.no2
                    )
                    
                    PollutantItem(
                        name: "SO₂",
                        value: String(format: "%.1f", airQuality.so2),
                        unit: "μg/m³",
                        threshold: 350.0,
                        current: airQuality.so2
                    )
                    
                    PollutantItem(
                        name: "CO",
                        value: String(format: "%.1f", airQuality.co),
                        unit: "mg/m³",
                        threshold: 10.0,
                        current: airQuality.co
                    )
                }
                
                // Last updated time
                HStack {
                    Text("更新时间: \(airQuality.lastUpdated.formatted(.dateTime.hour().minute()))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
        } else {
            // No air quality data available
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "aqi.medium")
                        .font(.title2)
                    Text("空气质量")
                        .font(.title2)
                        .bold()
                    Spacer()
                }
                
                Text("该城市暂无空气质量数据")
                    .foregroundColor(.secondary)
                    .padding()
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(12)
        }
    }
}

struct PollutantItem: View {
    let name: String
    let value: String
    let unit: String
    let threshold: Double
    let current: Double
    
    var exceedsThreshold: Bool {
        current > threshold
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(name)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 2) {
                Text(value)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(exceedsThreshold ? .red : .primary)
                
                Text(unit)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(exceedsThreshold ? Color.red : Color.green)
                        .frame(width: min(geometry.size.width * (current / threshold), geometry.size.width), height: 4)
                }
            }
            .frame(height: 4)
        }
    }
}

// Color extension to support hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
