import SwiftUI

struct WeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @State private var headerOpacity: Double = 1.0
    @State private var scrollOffset: CGFloat = 0
    @State private var contentAppear = false
    @State private var showSearch = false

    var body: some View {
        ZStack {
            // Animated background
            WeatherAnimationView(
                conditionType: viewModel.currentConditionType,
                isDay: viewModel.isDay
            )
            .animation(.easeInOut(duration: 1.5), value: viewModel.currentConditionType)
            .animation(.easeInOut(duration: 1.5), value: viewModel.isDay)

            if viewModel.locationUnavailable && viewModel.cities.isEmpty {
                // No location, no cities - show prompt
                noLocationView
            } else if viewModel.cities.isEmpty {
                // Waiting for location
                loadingView
            } else {
                // Page-style TabView for multiple cities
                TabView(selection: $viewModel.selectedCityIndex) {
                    ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                        cityWeatherPage(city: city)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .ignoresSafeArea()

                // Error banner
                if let error = viewModel.errorMessage {
                    VStack {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(.red.opacity(0.8))
                            .clipShape(Capsule())
                            .padding(.top, 50)
                        Spacer()
                    }
                    .transition(.move(edge: .top))
                }

                // Bottom toolbar
                VStack {
                    Spacer()
                    bottomToolbar
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                contentAppear = true
            }
        }
        .sheet(isPresented: $viewModel.showCityList) {
            CityListView(
                viewModel: DIContainer.shared.resolve(CityListViewModel.self),
                weatherViewModel: viewModel
            )
        }
        .sheet(isPresented: $showSearch) {
            SearchView(
                viewModel: DIContainer.shared.resolve(SearchViewModel.self),
                weatherViewModel: viewModel,
                onCityAdded: {}
            )
        }
    }

    // MARK: - City Weather Page
    @ViewBuilder
    private func cityWeatherPage(city: CityEntity) -> some View {
        if let forecast = viewModel.forecast(for: city) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header section
                    weatherHeader(city: city, weather: forecast.current)
                        .padding(.top, 60)

                    // Content section
                    VStack(spacing: 16) {
                        // Hourly forecast
                        HourlyForecastRow(hours: forecast.hourlyForecast)
                            .opacity(contentAppear ? 1 : 0)
                            .offset(y: contentAppear ? 0 : 20)

                        // Daily forecast
                        DailyForecastRow(
                            days: forecast.forecastDays,
                            currentTemp: forecast.current.tempC
                        )
                        .opacity(contentAppear ? 1 : 0)
                        .offset(y: contentAppear ? 0 : 20)

                        // Weather info grid
                        WeatherInfoGrid(weather: forecast.current, forecast: forecast)
                            .opacity(contentAppear ? 1 : 0)
                            .offset(y: contentAppear ? 0 : 20)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 80)
                }
            }
            .refreshable {
                viewModel.refreshCurrent()
            }
        } else {
            VStack(spacing: 16) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.2)
                Text("Loading weather for \(city.displayName)...")
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
    }

    // MARK: - Weather Header
    private func weatherHeader(city: CityEntity, weather: WeatherEntity) -> some View {
        VStack(spacing: 4) {
            // City name
            Text(city.displayName)
                .font(.system(size: 34, weight: .regular))
                .foregroundStyle(.white)

            // Subtitle for current location
            if city.isCurrentLocation && !city.name.isEmpty {
                Text(city.name)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.8))
            }

            // Temperature
            Text(weather.temperatureDisplay)
                .font(.system(size: 96, weight: .thin))
                .foregroundStyle(.white)
                .padding(.vertical, -10)

            // Condition
            Text(weather.conditionText)
                .font(.title3)
                .foregroundStyle(.white.opacity(0.9))

            // High/Low from forecast
            if let forecast = viewModel.forecast(for: viewModel.cities[safe: viewModel.selectedCityIndex] ?? CityEntity(name: "", region: "", country: "", latitude: 0, longitude: 0)),
               let today = forecast.forecastDays.first {
                Text("H:\(today.maxTempDisplay) L:\(today.minTempDisplay)")
                    .font(.title3)
                    .foregroundStyle(.white)
            }
        }
        .padding(.bottom, 30)
        .opacity(contentAppear ? 1 : 0)
        .scaleEffect(contentAppear ? 1 : 0.95)
    }

    // MARK: - Bottom Toolbar
    private var bottomToolbar: some View {
        VStack(spacing: 0) {
            Divider()
                .background(.white.opacity(0.3))

            HStack {
                // Map button (placeholder)
                Button {
                    // Map action
                } label: {
                    Image(systemName: "map")
                        .font(.title3)
                        .foregroundStyle(.white)
                }

                Spacer()

                // Page indicators
                HStack(spacing: 6) {
                    // Current location icon
                    if viewModel.cities.first?.isCurrentLocation == true {
                        Image(systemName: viewModel.selectedCityIndex == 0 ? "location.fill" : "location")
                            .font(.system(size: 8))
                            .foregroundStyle(.white)
                    }

                    // Dots for other cities
                    ForEach(Array(viewModel.cities.enumerated()), id: \.element.id) { index, city in
                        if !city.isCurrentLocation {
                            Circle()
                                .fill(.white.opacity(index == viewModel.selectedCityIndex ? 1.0 : 0.4))
                                .frame(width: 6, height: 6)
                        }
                    }
                }

                Spacer()

                // City list button
                Button {
                    viewModel.showCityList = true
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial.opacity(0.5))
        }
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .tint(.white)
                .scaleEffect(1.5)
            Text("Getting your location...")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    // MARK: - No Location View
    private var noLocationView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "location.slash.fill")
                .font(.system(size: 50))
                .foregroundStyle(.white.opacity(0.6))

            Text("Location Unavailable")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.white)

            Text("Enable location access in Settings or search for a city to get started.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                showSearch = true
            } label: {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Search for a City")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
            }

            Spacer()
        }
    }
}

// MARK: - Safe Array Access
extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
