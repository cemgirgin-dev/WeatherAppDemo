import Foundation

struct WeatherEntity: Identifiable, Codable, Equatable {
    let id: String
    let cityName: String
    let region: String
    let country: String
    let latitude: Double
    let longitude: Double
    let tempC: Double
    let tempF: Double
    let feelsLikeC: Double
    let feelsLikeF: Double
    let conditionText: String
    let conditionCode: Int
    let conditionIcon: String
    let windKph: Double
    let windDir: String
    let humidity: Int
    let cloud: Int
    let uv: Double
    let visibility: Double
    let pressure: Double
    let precipMM: Double
    let isDay: Bool
    let lastUpdated: String

    var temperatureDisplay: String {
        "\(Int(tempC))°"
    }

    var feelsLikeDisplay: String {
        "\(Int(feelsLikeC))°"
    }

    var highLowDisplay: String {
        "H:\(Int(tempC + 3))° L:\(Int(tempC - 3))°"
    }

    var windDisplay: String {
        "\(Int(windKph)) km/h"
    }

    var humidityDisplay: String {
        "\(humidity)%"
    }

    var uvDisplay: String {
        "\(Int(uv))"
    }

    var visibilityDisplay: String {
        "\(Int(visibility)) km"
    }

    var pressureDisplay: String {
        "\(Int(pressure)) hPa"
    }
}

enum WeatherConditionType: String, CaseIterable {
    case sunny
    case clear
    case partlyCloudy
    case cloudy
    case overcast
    case mist
    case fog
    case rain
    case lightRain
    case heavyRain
    case drizzle
    case thunderstorm
    case snow
    case lightSnow
    case heavySnow
    case sleet
    case blizzard
    case freezingRain
    case unknown

    var sfSymbol: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .clear: return "moon.stars.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .cloudy: return "cloud.fill"
        case .overcast: return "smoke.fill"
        case .mist, .fog: return "cloud.fog.fill"
        case .rain, .lightRain: return "cloud.rain.fill"
        case .heavyRain: return "cloud.heavyrain.fill"
        case .drizzle: return "cloud.drizzle.fill"
        case .thunderstorm: return "cloud.bolt.rain.fill"
        case .snow, .lightSnow: return "cloud.snow.fill"
        case .heavySnow, .blizzard: return "wind.snow"
        case .sleet: return "cloud.sleet.fill"
        case .freezingRain: return "cloud.hail.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}
