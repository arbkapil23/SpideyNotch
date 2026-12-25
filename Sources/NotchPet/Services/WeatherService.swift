import Foundation
import Combine
import SwiftUI

public struct HourlyForecastItem: Identifiable {
    public let id = UUID()
    public let timeString: String
    public let tempC: Int
    public let tempF: Int
    public let icon: String
    public let condition: String
}

public class WeatherService: ObservableObject {
    public static let shared = WeatherService()
    
    @Published public var temperatureC: Int = 26
    @Published public var temperatureF: Int = 79
    @Published public var feelsLikeC: Int = 27
    @Published public var feelsLikeF: Int = 81
    @Published public var conditionText: String = "Clear Skies"
    @Published public var conditionIcon: String = "sun.max.fill"
    @Published public var humidity: Int = 45
    @Published public var windSpeedKmh: Double = 9.0
    @Published public var uvIndex: Int = 4
    @Published public var aqiText: String = "Good (38)"
    @Published public var hourlyForecast: [HourlyForecastItem] = []
    @Published public var isLoading: Bool = false
    @Published public var lastUpdated: Date?
    
    private var cancellables = Set<AnyCancellable>()
    private var lastFetchTime: Date?
    
    public init() {
        // Automatically fetch weather when location updates
        LocationService.shared.$latitude
            .combineLatest(LocationService.shared.$longitude)
            .debounce(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .sink { [weak self] lat, lon in
                self?.fetchWeather(lat: lat, lon: lon)
            }
            .store(in: &cancellables)
        
        // Initial fetch with default coordinates
        fetchWeather(lat: LocationService.shared.latitude, lon: LocationService.shared.longitude)
    }
    
    public func refresh() {
        fetchWeather(lat: LocationService.shared.latitude, lon: LocationService.shared.longitude, force: true)
    }
    
    public func fetchWeather(lat: Double, lon: Double, force: Bool = false) {
        if !force, let last = lastFetchTime, Date().timeIntervalSince(last) < 300 {
            // Throttled to 5 minutes unless forced
            return
        }
        
        lastFetchTime = Date()
        isLoading = true
        
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&hourly=temperature_2m,weather_code&forecast_days=1"
        guard let url = URL(string: urlString) else {
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.isLoading = false
            }
            guard let data = data, error == nil else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let current = json["current"] as? [String: Any] {
                    
                    let tempC = Int(round(current["temperature_2m"] as? Double ?? 26.0))
                    let tempF = Int(round(Double(tempC) * 9.0 / 5.0 + 32.0))
                    let feelsC = Int(round(current["apparent_temperature"] as? Double ?? Double(tempC)))
                    let feelsF = Int(round(Double(feelsC) * 9.0 / 5.0 + 32.0))
                    let hum = Int(current["relative_humidity_2m"] as? Double ?? 45.0)
                    let wind = current["wind_speed_10m"] as? Double ?? 8.5
                    let code = current["weather_code"] as? Int ?? 0
                    
                    let (desc, icon) = WeatherService.interpretWMO(code: code)
                    
                    // Parse hourly
                    var hourlyItems: [HourlyForecastItem] = []
                    if let hourly = json["hourly"] as? [String: Any],
                       let times = hourly["time"] as? [String],
                       let temps = hourly["temperature_2m"] as? [Double],
                       let codes = hourly["weather_code"] as? [Int] {
                        
                        let currentHour = Calendar.current.component(.hour, from: Date())
                        var count = 0
                        for i in 0..<times.count {
                            // Find next hours from now
                            if i >= currentHour && count < 5 {
                                let hTempC = Int(round(temps[i]))
                                let hTempF = Int(round(Double(hTempC) * 9.0 / 5.0 + 32.0))
                                let hCode = codes[i]
                                let (hDesc, hIcon) = WeatherService.interpretWMO(code: hCode)
                                
                                let label: String
                                if count == 0 {
                                    label = "NOW"
                                } else {
                                    let hourVal = (currentHour + count) % 24
                                    let amPm = hourVal >= 12 ? "PM" : "AM"
                                    let displayH = hourVal % 12 == 0 ? 12 : hourVal % 12
                                    label = "\(displayH) \(amPm)"
                                }
                                
                                hourlyItems.append(HourlyForecastItem(
                                    timeString: label,
                                    tempC: hTempC,
                                    tempF: hTempF,
                                    icon: hIcon,
                                    condition: hDesc
                                ))
                                count += 1
                            }
                        }
                    }
                    
                    DispatchQueue.main.async {
                        self?.temperatureC = tempC
                        self?.temperatureF = tempF
                        self?.feelsLikeC = feelsC
                        self?.feelsLikeF = feelsF
                        self?.humidity = hum
                        self?.windSpeedKmh = wind
                        self?.conditionText = desc
                        self?.conditionIcon = icon
                        if !hourlyItems.isEmpty {
                            self?.hourlyForecast = hourlyItems
                        }
                        self?.lastUpdated = Date()
                    }
                }
            } catch {}
        }.resume()
    }
    
    public static func interpretWMO(code: Int) -> (String, String) {
        switch code {
        case 0:
            return ("Clear Skies", "sun.max.fill")
        case 1, 2:
            return ("Partly Cloudy", "cloud.sun.fill")
        case 3:
            return ("Overcast", "cloud.fill")
        case 45, 48:
            return ("Foggy", "cloud.fog.fill")
        case 51, 53, 55:
            return ("Light Drizzle", "cloud.drizzle.fill")
        case 61, 63, 65:
            return ("Rainy", "cloud.rain.fill")
        case 71, 73, 75:
            return ("Snow", "cloud.snow.fill")
        case 80, 81, 82:
            return ("Rain Showers", "cloud.heavyrain.fill")
        case 95, 96, 99:
            return ("Thunderstorm", "cloud.bolt.rain.fill")
        default:
            return ("Fair Weather", "sun.max.fill")
        }
    }
}
