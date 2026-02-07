import SwiftUI

struct WeatherInfoGrid: View {
    let weather: WeatherEntity
    let forecast: ForecastEntity?

    var body: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]

        LazyVGrid(columns: columns, spacing: 12) {
            // UV Index
            WeatherInfoCard(
                icon: "sun.max.fill",
                title: "UV INDEX",
                value: weather.uvDisplay,
                description: uvDescription
            )

            // Wind
            WeatherInfoCard(
                icon: "wind",
                title: "WIND",
                value: weather.windDisplay,
                description: "Direction: \(weather.windDir)"
            ) {
                WindDirectionView(direction: weather.windDir, speed: weather.windKph)
            }

            // Sunrise / Sunset
            if let today = forecast?.forecastDays.first {
                WeatherInfoCard(
                    icon: weather.isDay ? "sunset.fill" : "sunrise.fill",
                    title: weather.isDay ? "SUNSET" : "SUNRISE",
                    value: weather.isDay ? today.sunset : today.sunrise,
                    description: weather.isDay ? "Sunrise: \(today.sunrise)" : "Sunset: \(today.sunset)"
                )
            }

            // Feels Like
            WeatherInfoCard(
                icon: "thermometer.medium",
                title: "FEELS LIKE",
                value: weather.feelsLikeDisplay,
                description: feelsLikeDescription
            )

            // Humidity
            WeatherInfoCard(
                icon: "humidity.fill",
                title: "HUMIDITY",
                value: weather.humidityDisplay,
                description: humidityDescription
            ) {
                HumidityGaugeView(humidity: weather.humidity)
            }

            // Visibility
            WeatherInfoCard(
                icon: "eye.fill",
                title: "VISIBILITY",
                value: weather.visibilityDisplay,
                description: visibilityDescription
            )

            // Pressure
            WeatherInfoCard(
                icon: "gauge.medium",
                title: "PRESSURE",
                value: weather.pressureDisplay,
                description: pressureDescription
            )

            // Precipitation
            WeatherInfoCard(
                icon: "drop.fill",
                title: "PRECIPITATION",
                value: "\(weather.precipMM) mm",
                description: precipDescription
            )
        }
    }

    private var uvDescription: String {
        switch Int(weather.uv) {
        case 0...2: return "Low"
        case 3...5: return "Moderate"
        case 6...7: return "High"
        case 8...10: return "Very High"
        default: return "Extreme"
        }
    }

    private var feelsLikeDescription: String {
        let diff = weather.feelsLikeC - weather.tempC
        if abs(diff) < 2 { return "Similar to the actual temperature." }
        if diff > 0 { return "Humidity is making it feel warmer." }
        return "Wind is making it feel cooler."
    }

    private var humidityDescription: String {
        if weather.humidity > 70 { return "The dew point is \(Int(weather.tempC - 3))° right now." }
        if weather.humidity < 30 { return "Low humidity. Air feels dry." }
        return "Comfortable humidity levels."
    }

    private var visibilityDescription: String {
        if weather.visibility >= 10 { return "It's perfectly clear right now." }
        if weather.visibility >= 5 { return "Good visibility conditions." }
        return "Limited visibility."
    }

    private var pressureDescription: String {
        if weather.pressure > 1020 { return "High pressure system." }
        if weather.pressure < 1000 { return "Low pressure system." }
        return "Standard atmospheric pressure."
    }

    private var precipDescription: String {
        if weather.precipMM == 0 { return "No precipitation expected." }
        if weather.precipMM < 2.5 { return "Light precipitation." }
        return "Moderate to heavy precipitation."
    }
}

struct WeatherInfoCard<Content: View>: View {
    let icon: String
    let title: String
    let value: String
    let description: String
    let content: Content?

    @State private var appear = false

    init(icon: String, title: String, value: String, description: String,
         @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.value = value
        self.description = description
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(title)
                    .font(.caption2)
                    .tracking(0.5)
            }
            .foregroundStyle(.white.opacity(0.7))

            // Value
            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.white)

            Spacer()

            // Custom content or description
            if let content = content {
                content
            } else {
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(2)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .opacity(appear ? 1 : 0)
        .scaleEffect(appear ? 1 : 0.95)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appear = true
            }
        }
    }
}

extension WeatherInfoCard where Content == EmptyView {
    init(icon: String, title: String, value: String, description: String) {
        self.icon = icon
        self.title = title
        self.value = value
        self.description = description
        self.content = nil
    }
}

// MARK: - Wind Direction View
struct WindDirectionView: View {
    let direction: String
    let speed: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 1)
                .frame(width: 50, height: 50)

            // Direction labels
            ForEach(["N", "E", "S", "W"], id: \.self) { label in
                Text(label)
                    .font(.system(size: 8))
                    .foregroundStyle(.white.opacity(0.5))
                    .offset(y: -28)
                    .rotationEffect(directionAngle(for: label))
            }

            // Arrow
            Image(systemName: "location.north.fill")
                .font(.caption)
                .foregroundStyle(.white)
                .rotationEffect(.degrees(windDegrees))
        }
    }

    private func directionAngle(for label: String) -> Angle {
        switch label {
        case "N": return .degrees(0)
        case "E": return .degrees(90)
        case "S": return .degrees(180)
        case "W": return .degrees(270)
        default: return .degrees(0)
        }
    }

    private var windDegrees: Double {
        let directions = ["N": 0.0, "NNE": 22.5, "NE": 45.0, "ENE": 67.5,
                          "E": 90.0, "ESE": 112.5, "SE": 135.0, "SSE": 157.5,
                          "S": 180.0, "SSW": 202.5, "SW": 225.0, "WSW": 247.5,
                          "W": 270.0, "WNW": 292.5, "NW": 315.0, "NNW": 337.5]
        return directions[direction] ?? 0
    }
}

// MARK: - Humidity Gauge
struct HumidityGaugeView: View {
    let humidity: Int

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(.white.opacity(0.2))
                    .frame(height: 6)

                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: CGFloat(humidity) / 100.0 * 80, height: 6)
            }
            .frame(width: 80)

            HStack {
                Text("0")
                Spacer()
                Text("100")
            }
            .font(.system(size: 8))
            .foregroundStyle(.white.opacity(0.5))
            .frame(width: 80)
        }
    }
}
