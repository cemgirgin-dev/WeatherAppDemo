import SwiftUI

struct DailyForecastRow: View {
    let days: [ForecastDayEntity]
    let currentTemp: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.caption2)
                Text("\(days.count)-DAY FORECAST")
                    .font(.caption2)
                    .tracking(0.5)
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal)

            Divider()
                .background(.white.opacity(0.3))

            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                DailyItemView(
                    day: day,
                    minTempRange: overallMinTemp,
                    maxTempRange: overallMaxTemp,
                    currentTemp: index == 0 ? currentTemp : nil,
                    isToday: index == 0
                )

                if index < days.count - 1 {
                    Divider()
                        .background(.white.opacity(0.2))
                        .padding(.horizontal)
                }
            }
        }
        .padding(.vertical, 12)
        .glassBackground()
    }

    private var overallMinTemp: Double {
        days.map(\.minTempC).min() ?? 0
    }

    private var overallMaxTemp: Double {
        days.map(\.maxTempC).max() ?? 30
    }
}

struct DailyItemView: View {
    let day: ForecastDayEntity
    let minTempRange: Double
    let maxTempRange: Double
    let currentTemp: Double?
    let isToday: Bool

    @State private var barAppear = false

    var body: some View {
        HStack(spacing: 0) {
            // Day name
            Text(day.dayName)
                .font(.body)
                .foregroundStyle(.white)
                .frame(width: 50, alignment: .leading)

            Spacer()

            // Condition icon
            Image(systemName: conditionSymbol)
                .font(.title3)
                .symbolRenderingMode(.multicolor)
                .frame(width: 35)

            // Rain chance
            if day.dailyChanceOfRain > 30 {
                Text("\(day.dailyChanceOfRain)%")
                    .font(.caption2)
                    .foregroundStyle(.cyan)
                    .frame(width: 35)
            } else {
                Spacer()
                    .frame(width: 35)
            }

            // Min temp
            Text(day.minTempDisplay)
                .font(.body)
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 35, alignment: .trailing)

            // Temperature bar
            TemperatureBarView(
                minTemp: day.minTempC,
                maxTemp: day.maxTempC,
                overallMin: minTempRange,
                overallMax: maxTempRange,
                currentTemp: currentTemp,
                animate: barAppear
            )
            .frame(width: 100, height: 6)
            .padding(.horizontal, 8)

            // Max temp
            Text(day.maxTempDisplay)
                .font(.body)
                .fontWeight(.medium)
                .foregroundStyle(.white)
                .frame(width: 35, alignment: .trailing)
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                barAppear = true
            }
        }
    }

    private var conditionSymbol: String {
        let type = WeatherConditionMapper.mapConditionCode(day.conditionCode, isDay: true)
        return type.sfSymbol
    }
}

struct TemperatureBarView: View {
    let minTemp: Double
    let maxTemp: Double
    let overallMin: Double
    let overallMax: Double
    let currentTemp: Double?
    let animate: Bool

    var body: some View {
        GeometryReader { geometry in
            let totalRange = overallMax - overallMin
            let startFraction = totalRange > 0 ? (minTemp - overallMin) / totalRange : 0
            let endFraction = totalRange > 0 ? (maxTemp - overallMin) / totalRange : 1

            ZStack(alignment: .leading) {
                // Background track
                Capsule()
                    .fill(.white.opacity(0.15))

                // Temperature range bar
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: temperatureGradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(
                        width: animate ? geometry.size.width * (endFraction - startFraction) : 0
                    )
                    .offset(x: geometry.size.width * startFraction)

                // Current temperature indicator
                if let current = currentTemp, totalRange > 0 {
                    let currentFraction = (current - overallMin) / totalRange
                    Circle()
                        .fill(.white)
                        .frame(width: 6, height: 6)
                        .shadow(color: .black.opacity(0.3), radius: 1)
                        .offset(x: geometry.size.width * currentFraction - 3)
                        .opacity(animate ? 1 : 0)
                }
            }
        }
    }

    private var temperatureGradientColors: [Color] {
        let avgTemp = (minTemp + maxTemp) / 2
        if avgTemp < 0 {
            return [.blue, .cyan]
        } else if avgTemp < 10 {
            return [.cyan, .green]
        } else if avgTemp < 20 {
            return [.green, .yellow]
        } else if avgTemp < 30 {
            return [.yellow, .orange]
        } else {
            return [.orange, .red]
        }
    }
}
