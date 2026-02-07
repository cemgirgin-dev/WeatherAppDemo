import SwiftUI

struct HourlyForecastRow: View {
    let hours: [HourlyForecastEntity]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text("HOURLY FORECAST")
                    .font(.caption2)
                    .tracking(0.5)
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal)

            Divider()
                .background(.white.opacity(0.3))

            // Hourly scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(relevantHours) { hour in
                        HourlyItemView(hour: hour)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 12)
        .glassBackground()
    }

    private var relevantHours: [HourlyForecastEntity] {
        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"

        return hours.filter { hour in
            guard let hourDate = formatter.date(from: hour.time) else { return false }
            return hourDate >= now.addingTimeInterval(-3600)
        }
        .prefix(24)
        .map { $0 }
    }
}

struct HourlyItemView: View {
    let hour: HourlyForecastEntity
    @State private var appear = false

    var body: some View {
        VStack(spacing: 10) {
            Text(hour.hourDisplay)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.white)

            // Weather icon
            Image(systemName: conditionSymbol)
                .font(.title2)
                .symbolRenderingMode(.multicolor)
                .shadow(color: .black.opacity(0.2), radius: 1)

            // Rain chance
            if hour.chanceOfRain > 30 {
                Text("\(hour.chanceOfRain)%")
                    .font(.caption2)
                    .foregroundStyle(.cyan)
            }

            Text(hour.tempDisplay)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
        }
        .frame(width: 50)
        .opacity(appear ? 1 : 0)
        .offset(y: appear ? 0 : 10)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.05)) {
                appear = true
            }
        }
    }

    private var conditionSymbol: String {
        let type = WeatherConditionMapper.mapConditionCode(hour.conditionCode, isDay: hour.isDay)
        return type.sfSymbol
    }
}
