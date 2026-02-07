import Foundation
import WidgetKit

final class WidgetDataService {
    static let shared = WidgetDataService()
    private let suiteName = "group.cemgirgin.WeatherAppDemo"
    private let weatherKey = "widget_weather_data"

    private init() {}

    func updateWidgetData(forecast: ForecastEntity) {
        let userDefaults = UserDefaults(suiteName: suiteName) ?? .standard

        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"

        let hourlyData = forecast.hourlyForecast
            .filter { hour in
                guard let hourDate = formatter.date(from: hour.time) else { return false }
                return hourDate >= now.addingTimeInterval(-3600)
            }
            .prefix(5)
            .map { hour in
                WidgetHourlyData(
                    time: hour.hourDisplay,
                    temp: hour.tempDisplay,
                    code: hour.conditionCode,
                    isDay: hour.isDay
                )
            }

        let data = SharedWeatherData(
            cityName: forecast.cityName,
            temperature: forecast.current.tempC,
            conditionText: forecast.current.conditionText,
            conditionCode: forecast.current.conditionCode,
            isDay: forecast.current.isDay,
            highTemp: forecast.forecastDays.first?.maxTempC ?? forecast.current.tempC,
            lowTemp: forecast.forecastDays.first?.minTempC ?? forecast.current.tempC,
            hourlyForecasts: Array(hourlyData),
            lastUpdated: now
        )

        if let encoded = try? JSONEncoder().encode(data) {
            userDefaults.set(encoded, forKey: weatherKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

// Re-declare shared types used by both app and widget
struct SharedWeatherData: Codable {
    let cityName: String
    let temperature: Double
    let conditionText: String
    let conditionCode: Int
    let isDay: Bool
    let highTemp: Double
    let lowTemp: Double
    let hourlyForecasts: [WidgetHourlyData]
    let lastUpdated: Date
}

struct WidgetHourlyData: Codable {
    let time: String
    let temp: String
    let code: Int
    let isDay: Bool
}
