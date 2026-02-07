import Foundation

struct ForecastEntity: Codable, Equatable {
    let cityName: String
    let region: String
    let country: String
    let latitude: Double
    let longitude: Double
    let current: WeatherEntity
    let forecastDays: [ForecastDayEntity]
    let hourlyForecast: [HourlyForecastEntity]
}

struct ForecastDayEntity: Identifiable, Codable, Equatable {
    var id: String { date }
    let date: String
    let maxTempC: Double
    let minTempC: Double
    let avgTempC: Double
    let conditionText: String
    let conditionCode: Int
    let conditionIcon: String
    let maxWindKph: Double
    let totalPrecipMM: Double
    let avgHumidity: Double
    let dailyChanceOfRain: Int
    let dailyChanceOfSnow: Int
    let uv: Double
    let sunrise: String
    let sunset: String

    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let dateObj = formatter.date(from: date) else { return date }

        let calendar = Calendar.current
        if calendar.isDateInToday(dateObj) { return "Today" }

        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"
        return dayFormatter.string(from: dateObj)
    }

    var maxTempDisplay: String { "\(Int(maxTempC))°" }
    var minTempDisplay: String { "\(Int(minTempC))°" }
}

struct HourlyForecastEntity: Identifiable, Codable, Equatable {
    var id: String { time }
    let time: String
    let tempC: Double
    let conditionText: String
    let conditionCode: Int
    let conditionIcon: String
    let isDay: Bool
    let chanceOfRain: Int
    let windKph: Double
    let humidity: Int

    var hourDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        guard let dateObj = formatter.date(from: time) else { return time }

        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: dateObj)
        let now = Date()
        let currentHour = calendar.component(.hour, from: now)

        if calendar.isDate(dateObj, inSameDayAs: now) && hour == currentHour {
            return "Now"
        }

        let hourFormatter = DateFormatter()
        hourFormatter.dateFormat = "ha"
        return hourFormatter.string(from: dateObj).lowercased()
    }

    var tempDisplay: String { "\(Int(tempC))°" }
}
