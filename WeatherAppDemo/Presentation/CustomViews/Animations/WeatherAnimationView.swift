import SwiftUI

struct WeatherAnimationView: View {
    let conditionType: WeatherConditionType
    let isDay: Bool

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: WeatherConditionMapper.gradientColors(for: conditionType, isDay: isDay),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Night effects
            if !isDay {
                StarryNightView(showMoon: conditionType == .clear || conditionType == .partlyCloudy)
            }

            // Weather-specific animations
            switch conditionType {
            case .sunny:
                if isDay {
                    SunnyAnimationView()
                }

            case .clear:
                EmptyView()

            case .partlyCloudy:
                CloudAnimationView(density: .few)
                if isDay {
                    SunnyAnimationView()
                        .opacity(0.7)
                }

            case .cloudy:
                CloudAnimationView(density: .scattered)

            case .overcast:
                CloudAnimationView(density: .overcast)

            case .mist, .fog:
                MistAnimationView()

            case .lightRain, .drizzle:
                CloudAnimationView(density: .scattered)
                RainAnimationView(intensity: .light)

            case .rain:
                CloudAnimationView(density: .overcast)
                RainAnimationView(intensity: .moderate)

            case .heavyRain:
                CloudAnimationView(density: .overcast)
                RainAnimationView(intensity: .heavy)

            case .thunderstorm:
                CloudAnimationView(density: .overcast)
                ThunderstormAnimationView()

            case .lightSnow:
                CloudAnimationView(density: .scattered)
                SnowAnimationView(intensity: .light)

            case .snow:
                CloudAnimationView(density: .overcast)
                SnowAnimationView(intensity: .moderate)

            case .heavySnow, .blizzard:
                CloudAnimationView(density: .overcast)
                SnowAnimationView(intensity: .heavy)

            case .sleet, .freezingRain:
                CloudAnimationView(density: .overcast)
                RainAnimationView(intensity: .moderate)
                SnowAnimationView(intensity: .light)

            case .unknown:
                EmptyView()
            }
        }
    }
}
