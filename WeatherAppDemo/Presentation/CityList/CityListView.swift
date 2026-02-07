import SwiftUI

struct CityListView: View {
    @ObservedObject var viewModel: CityListViewModel
    @ObservedObject var weatherViewModel: WeatherViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showSearch = false
    @State private var editMode: EditMode = .inactive
    @State private var appear = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                            CityWeatherCard(
                                city: city,
                                weather: viewModel.cityWeather[city.id],
                                conditionType: viewModel.conditionType(for: city),
                                isDay: viewModel.cityWeather[city.id]?.isDay ?? true
                            )
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 20)
                            .animation(
                                .easeOut(duration: 0.5).delay(Double(index) * 0.1),
                                value: appear
                            )
                            .onTapGesture {
                                weatherViewModel.selectedCityIndex = index
                                dismiss()
                            }
                            .contextMenu {
                                if !city.isCurrentLocation {
                                    Button(role: .destructive) {
                                        withAnimation {
                                            viewModel.removeCity(city, from: weatherViewModel)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Weather")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSearch = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.body)
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    if editMode == .active {
                        Button("Done") {
                            editMode = .inactive
                        }
                    }
                }
            }
            .searchable(text: .constant(""), prompt: "Search for a city or airport")
            .onAppear {
                viewModel.loadCities(from: weatherViewModel)
                withAnimation {
                    appear = true
                }
            }
            .sheet(isPresented: $showSearch) {
                SearchView(
                    viewModel: DIContainer.shared.resolve(SearchViewModel.self),
                    weatherViewModel: weatherViewModel,
                    onCityAdded: {
                        viewModel.loadCities(from: weatherViewModel)
                    }
                )
            }
        }
    }
}

// MARK: - City Weather Card
struct CityWeatherCard: View {
    let city: CityEntity
    let weather: WeatherEntity?
    let conditionType: WeatherConditionType
    let isDay: Bool

    @State private var cardAppear = false

    var body: some View {
        ZStack {
            // Animated background for card
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: WeatherConditionMapper.gradientColors(for: conditionType, isDay: isDay),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 120)
                .overlay(
                    // Mini weather animation
                    ZStack {
                        switch conditionType {
                        case .rain, .lightRain, .heavyRain, .drizzle:
                            miniRainEffect
                        case .snow, .lightSnow, .heavySnow:
                            miniSnowEffect
                        case .thunderstorm:
                            miniThunderstormEffect
                        case .cloudy, .overcast, .partlyCloudy:
                            miniCloudEffect
                        default:
                            EmptyView()
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                )

            // Content
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(city.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text(city.isCurrentLocation ? (city.name.isEmpty ? "Current Location" : city.name) : city.subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))

                    Spacer()

                    Text(weather?.conditionText ?? "Loading...")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(weather?.temperatureDisplay ?? "--°")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(.white)

                    Spacer()

                    if let weather = weather {
                        Text("H:\(Int(weather.tempC + 3))° L:\(Int(weather.tempC - 3))°")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .frame(height: 120)
        .scaleEffect(cardAppear ? 1 : 0.95)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                cardAppear = true
            }
        }
    }

    // MARK: - Mini Weather Effects
    private var miniRainEffect: some View {
        Canvas { context, size in
            for _ in 0..<15 {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                var path = Path()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x - 1, y: y + 10))
                context.opacity = 0.3
                context.stroke(path, with: .color(.white), lineWidth: 0.5)
            }
        }
    }

    private var miniSnowEffect: some View {
        Canvas { context, size in
            for _ in 0..<12 {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                let r = CGFloat.random(in: 1...2)
                let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                context.opacity = 0.4
                context.fill(Circle().path(in: rect), with: .color(.white))
            }
        }
    }

    private var miniThunderstormEffect: some View {
        Canvas { context, size in
            // Rain
            for _ in 0..<15 {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                var path = Path()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x - 1, y: y + 10))
                context.opacity = 0.25
                context.stroke(path, with: .color(.white), lineWidth: 0.5)
            }
        }
    }

    private var miniCloudEffect: some View {
        Canvas { context, size in
            for i in 0..<3 {
                let x = CGFloat(i) * size.width / 3 + 20
                let y = CGFloat.random(in: 10...40)
                let w = CGFloat.random(in: 40...70)
                let h = CGFloat.random(in: 15...25)

                let circles: [(CGFloat, CGFloat, CGFloat)] = [
                    (x, y, h * 0.4),
                    (x + w * 0.2, y - h * 0.15, h * 0.5),
                    (x + w * 0.4, y, h * 0.35)
                ]

                for (cx, cy, r) in circles {
                    let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                    context.opacity = 0.2
                    context.fill(Circle().path(in: rect), with: .color(.white))
                }
            }
        }
    }
}
