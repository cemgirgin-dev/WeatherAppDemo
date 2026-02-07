import SwiftUI

struct WeatherConditionMapper {

    static func mapConditionCode(_ code: Int, isDay: Bool) -> WeatherConditionType {
        switch code {
        case 1000:
            return isDay ? .sunny : .clear
        case 1003:
            return .partlyCloudy
        case 1006:
            return .cloudy
        case 1009:
            return .overcast
        case 1030, 1135, 1147:
            return .mist
        case 1063, 1150, 1153, 1180, 1183:
            return .lightRain
        case 1066, 1210, 1213:
            return .lightSnow
        case 1069, 1204, 1207, 1249, 1252:
            return .sleet
        case 1072, 1168, 1171:
            return .freezingRain
        case 1087, 1273, 1276:
            return .thunderstorm
        case 1114, 1117:
            return .blizzard
        case 1186, 1189, 1192, 1195, 1240, 1243, 1246:
            return .rain
        case 1198, 1201:
            return .freezingRain
        case 1216, 1219, 1222, 1225, 1255, 1258:
            return .snow
        case 1237, 1261, 1264:
            return .sleet
        case 1279, 1282:
            return .thunderstorm
        default:
            return .unknown
        }
    }

    static func gradientColors(for conditionType: WeatherConditionType, isDay: Bool) -> [Color] {
        if !isDay {
            return nightGradient(for: conditionType)
        }
        return dayGradient(for: conditionType)
    }

    private static func dayGradient(for condition: WeatherConditionType) -> [Color] {
        switch condition {
        case .sunny, .clear:
            return [Color(red: 0.15, green: 0.5, blue: 0.95),
                    Color(red: 0.4, green: 0.7, blue: 1.0)]
        case .partlyCloudy:
            return [Color(red: 0.3, green: 0.55, blue: 0.85),
                    Color(red: 0.5, green: 0.7, blue: 0.9)]
        case .cloudy, .overcast:
            return [Color(red: 0.45, green: 0.5, blue: 0.6),
                    Color(red: 0.6, green: 0.65, blue: 0.7)]
        case .mist, .fog:
            return [Color(red: 0.55, green: 0.6, blue: 0.65),
                    Color(red: 0.7, green: 0.75, blue: 0.8)]
        case .rain, .lightRain, .heavyRain, .drizzle:
            return [Color(red: 0.25, green: 0.3, blue: 0.45),
                    Color(red: 0.4, green: 0.45, blue: 0.55)]
        case .thunderstorm:
            return [Color(red: 0.15, green: 0.15, blue: 0.25),
                    Color(red: 0.3, green: 0.25, blue: 0.4)]
        case .snow, .lightSnow, .heavySnow, .blizzard:
            return [Color(red: 0.6, green: 0.7, blue: 0.8),
                    Color(red: 0.75, green: 0.82, blue: 0.9)]
        case .sleet, .freezingRain:
            return [Color(red: 0.35, green: 0.4, blue: 0.55),
                    Color(red: 0.5, green: 0.55, blue: 0.65)]
        case .unknown:
            return [Color(red: 0.3, green: 0.5, blue: 0.8),
                    Color(red: 0.5, green: 0.7, blue: 0.9)]
        }
    }

    private static func nightGradient(for condition: WeatherConditionType) -> [Color] {
        switch condition {
        case .sunny, .clear:
            return [Color(red: 0.05, green: 0.05, blue: 0.2),
                    Color(red: 0.1, green: 0.1, blue: 0.35)]
        case .partlyCloudy:
            return [Color(red: 0.08, green: 0.08, blue: 0.22),
                    Color(red: 0.15, green: 0.15, blue: 0.35)]
        case .cloudy, .overcast:
            return [Color(red: 0.12, green: 0.12, blue: 0.2),
                    Color(red: 0.2, green: 0.2, blue: 0.3)]
        case .mist, .fog:
            return [Color(red: 0.15, green: 0.15, blue: 0.22),
                    Color(red: 0.25, green: 0.25, blue: 0.32)]
        case .rain, .lightRain, .heavyRain, .drizzle:
            return [Color(red: 0.08, green: 0.08, blue: 0.18),
                    Color(red: 0.15, green: 0.15, blue: 0.25)]
        case .thunderstorm:
            return [Color(red: 0.05, green: 0.02, blue: 0.12),
                    Color(red: 0.12, green: 0.08, blue: 0.2)]
        case .snow, .lightSnow, .heavySnow, .blizzard:
            return [Color(red: 0.15, green: 0.18, blue: 0.25),
                    Color(red: 0.22, green: 0.25, blue: 0.35)]
        case .sleet, .freezingRain:
            return [Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.18, green: 0.18, blue: 0.28)]
        case .unknown:
            return [Color(red: 0.05, green: 0.05, blue: 0.2),
                    Color(red: 0.1, green: 0.1, blue: 0.35)]
        }
    }
}
