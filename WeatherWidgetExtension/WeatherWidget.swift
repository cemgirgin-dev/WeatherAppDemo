import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct WeatherEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let temperature: String
    let conditionText: String
    let conditionCode: Int
    let isDay: Bool
    let highTemp: String
    let lowTemp: String
    let hourlyForecasts: [WidgetHourlyData]
    let isPlaceholder: Bool

    static var placeholder: WeatherEntry {
        WeatherEntry(
            date: Date(),
            cityName: "Istanbul",
            temperature: "22°",
            conditionText: "Sunny",
            conditionCode: 1000,
            isDay: true,
            highTemp: "25°",
            lowTemp: "18°",
            hourlyForecasts: [
                WidgetHourlyData(time: "Now", temp: "22°", code: 1000, isDay: true),
                WidgetHourlyData(time: "1pm", temp: "23°", code: 1000, isDay: true),
                WidgetHourlyData(time: "2pm", temp: "24°", code: 1003, isDay: true),
                WidgetHourlyData(time: "3pm", temp: "24°", code: 1003, isDay: true),
                WidgetHourlyData(time: "4pm", temp: "23°", code: 1006, isDay: true),
            ],
            isPlaceholder: true
        )
    }
}

struct WidgetHourlyData: Codable {
    let time: String
    let temp: String
    let code: Int
    let isDay: Bool
}

// MARK: - Shared Data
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

// MARK: - Timeline Provider
struct WeatherTimelineProvider: TimelineProvider {
    private let suiteName = "group.cemgirgin.WeatherAppDemo"
    private let weatherKey = "widget_weather_data"

    func placeholder(in context: Context) -> WeatherEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        if let entry = loadWeatherEntry() {
            completion(entry)
        } else {
            completion(.placeholder)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: currentDate)!

        if let entry = loadWeatherEntry() {
            let timeline = Timeline(entries: [entry], policy: .after(refreshDate))
            completion(timeline)
        } else {
            let entry = WeatherEntry.placeholder
            let timeline = Timeline(entries: [entry], policy: .after(refreshDate))
            completion(timeline)
        }
    }

    private func loadWeatherEntry() -> WeatherEntry? {
        guard let userDefaults = UserDefaults(suiteName: suiteName),
              let data = userDefaults.data(forKey: weatherKey),
              let weatherData = try? JSONDecoder().decode(SharedWeatherData.self, from: data) else {
            return nil
        }

        return WeatherEntry(
            date: Date(),
            cityName: weatherData.cityName,
            temperature: "\(Int(weatherData.temperature))°",
            conditionText: weatherData.conditionText,
            conditionCode: weatherData.conditionCode,
            isDay: weatherData.isDay,
            highTemp: "\(Int(weatherData.highTemp))°",
            lowTemp: "\(Int(weatherData.lowTemp))°",
            hourlyForecasts: weatherData.hourlyForecasts,
            isPlaceholder: false
        )
    }
}

// MARK: - Small Widget View
struct SmallWeatherWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        ZStack {
            // Gradient background
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: widgetGradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.cityName)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)

                Text(entry.temperature)
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(.white)

                Text(entry.conditionText)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))

                Spacer()

                HStack {
                    Text("H:\(entry.highTemp)")
                    Text("L:\(entry.lowTemp)")
                }
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var widgetGradientColors: [Color] {
        let conditionType = mapConditionCode(entry.conditionCode, isDay: entry.isDay)
        if entry.isDay {
            switch conditionType {
            case "sunny": return [Color(red: 0.15, green: 0.5, blue: 0.95), Color(red: 0.4, green: 0.7, blue: 1.0)]
            case "cloudy": return [Color(red: 0.45, green: 0.5, blue: 0.6), Color(red: 0.6, green: 0.65, blue: 0.7)]
            case "rain": return [Color(red: 0.25, green: 0.3, blue: 0.45), Color(red: 0.4, green: 0.45, blue: 0.55)]
            case "snow": return [Color(red: 0.6, green: 0.7, blue: 0.8), Color(red: 0.75, green: 0.82, blue: 0.9)]
            case "thunder": return [Color(red: 0.15, green: 0.15, blue: 0.25), Color(red: 0.3, green: 0.25, blue: 0.4)]
            default: return [Color(red: 0.3, green: 0.5, blue: 0.8), Color(red: 0.5, green: 0.7, blue: 0.9)]
            }
        } else {
            return [Color(red: 0.05, green: 0.05, blue: 0.2), Color(red: 0.1, green: 0.1, blue: 0.35)]
        }
    }

    private func mapConditionCode(_ code: Int, isDay: Bool) -> String {
        switch code {
        case 1000: return "sunny"
        case 1003, 1006, 1009: return "cloudy"
        case 1063, 1150, 1153, 1180, 1183, 1186, 1189, 1192, 1195, 1240, 1243, 1246: return "rain"
        case 1066, 1114, 1117, 1210, 1213, 1216, 1219, 1222, 1225, 1255, 1258: return "snow"
        case 1087, 1273, 1276, 1279, 1282: return "thunder"
        default: return "other"
        }
    }
}

// MARK: - Medium Widget View
struct MediumWeatherWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        ZStack {
            ContainerRelativeShape()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.15, green: 0.5, blue: 0.95), Color(red: 0.4, green: 0.7, blue: 1.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 8) {
                // Top section
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.cityName)
                            .font(.caption)
                            .fontWeight(.semibold)
                        Text(entry.temperature)
                            .font(.system(size: 28, weight: .light))
                        Text(entry.conditionText)
                            .font(.caption2)
                            .opacity(0.8)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Image(systemName: conditionSymbol)
                            .font(.title)
                            .symbolRenderingMode(.multicolor)
                        HStack(spacing: 4) {
                            Text("H:\(entry.highTemp)")
                            Text("L:\(entry.lowTemp)")
                        }
                        .font(.caption2)
                        .opacity(0.8)
                    }
                }

                Divider()
                    .background(.white.opacity(0.3))

                // Hourly section
                HStack(spacing: 0) {
                    ForEach(entry.hourlyForecasts.prefix(5), id: \.time) { hour in
                        VStack(spacing: 4) {
                            Text(hour.time)
                                .font(.caption2)
                                .opacity(0.8)
                            Image(systemName: hourSymbol(code: hour.code, isDay: hour.isDay))
                                .font(.caption)
                                .symbolRenderingMode(.multicolor)
                            Text(hour.temp)
                                .font(.caption2)
                                .fontWeight(.medium)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .foregroundStyle(.white)
            .padding(12)
        }
    }

    private var conditionSymbol: String {
        switch entry.conditionCode {
        case 1000: return entry.isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1003: return "cloud.sun.fill"
        case 1006, 1009: return "cloud.fill"
        case 1030, 1135, 1147: return "cloud.fog.fill"
        case 1063, 1150, 1153, 1180, 1183: return "cloud.drizzle.fill"
        case 1186, 1189, 1192, 1195, 1240, 1243, 1246: return "cloud.rain.fill"
        case 1087, 1273, 1276: return "cloud.bolt.rain.fill"
        case 1066, 1114, 1210, 1213, 1216, 1219: return "cloud.snow.fill"
        default: return "cloud.fill"
        }
    }

    private func hourSymbol(code: Int, isDay: Bool) -> String {
        switch code {
        case 1000: return isDay ? "sun.max.fill" : "moon.fill"
        case 1003: return "cloud.sun.fill"
        case 1006, 1009: return "cloud.fill"
        case 1063, 1180, 1183, 1186, 1189, 1192, 1195: return "cloud.rain.fill"
        case 1066, 1210, 1213, 1216, 1219: return "cloud.snow.fill"
        case 1087, 1273, 1276: return "cloud.bolt.fill"
        default: return "cloud.fill"
        }
    }
}

// MARK: - Widget Configuration
struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Weather")
        .description("See current weather conditions at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WeatherWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WeatherEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWeatherWidgetView(entry: entry)
        case .systemMedium:
            MediumWeatherWidgetView(entry: entry)
        default:
            SmallWeatherWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Bundle
@main
struct WeatherWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeatherWidget()
    }
}

// MARK: - Preview
#Preview(as: .systemSmall) {
    WeatherWidget()
} timeline: {
    WeatherEntry.placeholder
}

#Preview(as: .systemMedium) {
    WeatherWidget()
} timeline: {
    WeatherEntry.placeholder
}
