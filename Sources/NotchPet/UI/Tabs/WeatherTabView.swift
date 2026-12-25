import SwiftUI

public struct WeatherTabView: View {
    @ObservedObject private var weather = WeatherService.shared
    @ObservedObject private var locationService = LocationService.shared
    @State private var showCelsius: Bool = true
    
    public init() {}
    
    private var tempDisplay: String {
        showCelsius ? "\(weather.temperatureC)°C" : "\(weather.temperatureF)°F"
    }
    
    private var subTempDisplay: String {
        let altTemp = showCelsius ? "\(weather.temperatureF)°F" : "\(weather.temperatureC)°C"
        let feels = showCelsius ? "\(weather.feelsLikeC)°C" : "\(weather.feelsLikeF)°F"
        return "\(weather.conditionText.uppercased()) • \(altTemp) • FEELS LIKE \(feels)"
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // Column 1: Current Weather & Environment
            VStack(alignment: .leading, spacing: 10) {
                // Header
                HStack(spacing: 6) {
                    Image(systemName: "newspaper.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(NotchTab.weather.tintColor)
                    Text("DAILY BUGLE WEATHER DESK")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    
                    Text(locationService.shortLocation.uppercased())
                        .font(.system(size: 8, weight: .black, design: .monospaced))
                        .foregroundColor(NotchTab.weather.tintColor)
                        .lineLimit(1)
                }
                
                // Hero Weather Gauge
                HStack(spacing: 14) {
                    Image(systemName: weather.conditionIcon)
                        .font(.system(size: 38))
                        .foregroundColor(NotchTab.weather.tintColor)
                        .shadow(color: NotchTab.weather.tintColor.opacity(0.6), radius: 8, x: 0, y: 2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(tempDisplay)
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                            
                            Button {
                                showCelsius.toggle()
                            } label: {
                                Text(showCelsius ? "⇄ °F" : "⇄ °C")
                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color.cyan)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1.5)
                                    .background(Color.cyan.opacity(0.12))
                                    .cornerRadius(4)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Text(subTempDisplay)
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(NotchTab.weather.tintColor)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                .padding(10)
                .background(Color.white.opacity(0.04))
                .cornerRadius(12)
                
                // Key Environment Metrics Grid
                VStack(spacing: 6) {
                    WeatherStatRow(icon: "humidity.fill", label: "Humidity", value: "\(weather.humidity)%", color: .blue)
                    WeatherStatRow(icon: "wind", label: "Wind Speed", value: "\(Int(round(weather.windSpeedKmh))) km/h", color: .teal)
                    WeatherStatRow(icon: "aqi.medium", label: "Air Quality", value: weather.aqiText, color: .green)
                    WeatherStatRow(icon: "location.north.circle.fill", label: "Coordinates", value: locationService.coordinatesText, color: .orange)
                }
                .padding(8)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)
                
                Spacer()
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [NotchTab.weather.tintColor.opacity(0.60), Color.red.opacity(0.20), Color.cyan.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            
            // Column 2: Hourly Radar & Spider Advisory
            VStack(alignment: .leading, spacing: 10) {
                // Header
                HStack(spacing: 6) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.cyan)
                    Text("HOURLY FORECAST & ADVISORY")
                        .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    
                    Button {
                        weather.refresh()
                    } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 8, weight: .bold))
                                .rotationEffect(.degrees(weather.isLoading ? 360 : 0))
                                .animation(weather.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: weather.isLoading)
                            Text("REFRESH")
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(Color.cyan)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Color.cyan.opacity(0.12))
                        .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                
                // 5-Hour Dynamic Forecast Strip
                HStack(spacing: 6) {
                    if weather.hourlyForecast.isEmpty {
                        ForEach(0..<5, id: \.self) { i in
                            HourlyPill(time: i == 0 ? "NOW" : "+ \(i)h", icon: weather.conditionIcon, temp: "\(weather.temperatureC)°", color: .orange)
                        }
                    } else {
                        ForEach(weather.hourlyForecast.prefix(5)) { item in
                            let tempStr = showCelsius ? "\(item.tempC)°" : "\(item.tempF)°"
                            HourlyPill(time: item.timeString, icon: item.icon, temp: tempStr, color: .orange)
                        }
                    }
                }
                
                // Telemetry Inset
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: "globe.asia.australia.fill")
                            .font(.system(size: 9))
                            .foregroundColor(Color.cyan)
                        Text("SECTOR LOCATION")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                        Text(locationService.userLocation)
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    
                    HStack {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 9))
                            .foregroundColor(Color.cyan)
                        Text("RADAR TELEMETRY")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                        Text("OPEN-METEO LIVE FEED")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
                .padding(8)
                .background(Color.white.opacity(0.04))
                .cornerRadius(10)
                
                Spacer()
                
                // Spider Weather Advisory Banner
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 8))
                            .foregroundColor(NotchTab.weather.tintColor)
                        Text("SPIDER-SENSE PATROL ADVISORY")
                            .font(.system(size: 7.5, weight: .black, design: .monospaced))
                            .foregroundColor(NotchTab.weather.tintColor)
                    }
                    Text(weather.conditionText.contains("Rain") || weather.conditionText.contains("Drizzle")
                         ? "Wet surfaces detected. Caution swinging on slick brick towers and cables."
                         : "Optimal patrol visibility. Stable atmospheric density across the skyline.")
                        .font(.system(size: 8.5, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(NotchTab.weather.tintColor.opacity(0.08))
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(NotchTab.weather.tintColor.opacity(0.25), lineWidth: 0.8))
            }
            .padding(12)
            .frame(width: 422, height: 350)
            .background(Color.black.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.cyan.opacity(0.60), Color.red.opacity(0.20), NotchTab.weather.tintColor.opacity(0.40)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
        }
        .frame(width: 856, height: 350)
    }
}

struct HourlyPill: View {
    let time: String
    let icon: String
    let temp: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(time)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(color)
            Text(temp)
                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.04))
        .cornerRadius(8)
    }
}

struct WeatherStatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 9.5))
                .foregroundColor(color)
                .frame(width: 14)
            Text(label)
                .font(.system(size: 9.5))
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
    }
}
