import Foundation
import Combine
import WidgetKit
import os.log

private let logger = Logger(subsystem: "cemgirgin.WeatherAppDemo", category: "WeatherViewModel")

final class WeatherViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var forecasts: [String: ForecastEntity] = [:]
    @Published var cities: [CityEntity] = []
    @Published var selectedCityIndex: Int = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showCityList = false
    @Published var locationUnavailable = false

    // MARK: - Dependencies
    private let getForecastUseCase: GetForecastUseCaseProtocol
    private let cityRepository: CityRepositoryProtocol
    let locationManager: LocationManager
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var currentForecast: ForecastEntity? {
        guard selectedCityIndex >= 0, selectedCityIndex < cities.count else { return nil }
        let city = cities[selectedCityIndex]
        return forecasts[city.id]
    }

    var currentWeather: WeatherEntity? {
        currentForecast?.current
    }

    var currentConditionType: WeatherConditionType {
        guard let weather = currentWeather else { return .sunny }
        return WeatherConditionMapper.mapConditionCode(weather.conditionCode, isDay: weather.isDay)
    }

    var isDay: Bool {
        currentWeather?.isDay ?? true
    }

    var hasContent: Bool {
        !cities.isEmpty
    }

    // MARK: - Init
    init(getForecastUseCase: GetForecastUseCaseProtocol,
         cityRepository: CityRepositoryProtocol,
         locationManager: LocationManager) {
        self.getForecastUseCase = getForecastUseCase
        self.cityRepository = cityRepository
        self.locationManager = locationManager

        logger.info("WeatherViewModel initialized")
        setupBindings()
    }

    // MARK: - Setup
    private func setupBindings() {
        // Listen for location updates
        locationManager.$currentLocation
            .compactMap { $0 }
            .first()
            .sink { [weak self] location in
                logger.info("ViewModel received location: \(location.coordinate.latitude), \(location.coordinate.longitude)")
                self?.handleLocationUpdate(latitude: location.coordinate.latitude,
                                          longitude: location.coordinate.longitude)
            }
            .store(in: &cancellables)

        // Listen for city name changes
        locationManager.$cityName
            .sink { [weak self] name in
                guard !name.isEmpty, let self = self else { return }
                logger.info("City name updated: \(name)")
                if let index = self.cities.firstIndex(where: { $0.isCurrentLocation }) {
                    let old = self.cities[index]
                    self.cities[index] = CityEntity(
                        id: old.id,
                        name: name,
                        region: old.region,
                        country: old.country,
                        latitude: old.latitude,
                        longitude: old.longitude,
                        isCurrentLocation: true
                    )
                }
            }
            .store(in: &cancellables)

        // Handle location denied
        locationManager.$locationDenied
            .filter { $0 }
            .first()
            .sink { [weak self] _ in
                logger.warning("Location denied -> handleLocationUnavailable")
                self?.handleLocationUnavailable()
            }
            .store(in: &cancellables)

        // Handle location failure
        locationManager.$locationFailed
            .filter { $0 }
            .first()
            .sink { [weak self] _ in
                logger.warning("Location failed -> handleLocationUnavailable")
                self?.handleLocationUnavailable()
            }
            .store(in: &cancellables)
    }

    // MARK: - Public Methods
    func onAppear() {
        logger.info("onAppear called")
        loadSavedCities()
        locationManager.requestPermission()

        // Timeout: if no location after 5 seconds, show whatever we have
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            guard let self = self else { return }
            logger.info("Timeout check - cities count: \(self.cities.count), locationUnavailable: \(self.locationUnavailable)")
            if self.cities.isEmpty {
                logger.warning("Timeout! No cities after 5s -> handleLocationUnavailable")
                self.handleLocationUnavailable()
            }
        }
    }

    func refreshAll() {
        for city in cities {
            fetchForecast(for: city)
        }
    }

    func refreshCurrent() {
        guard selectedCityIndex >= 0, selectedCityIndex < cities.count else { return }
        fetchForecast(for: cities[selectedCityIndex])
    }

    func addCity(_ city: CityEntity) {
        guard !cities.contains(where: { $0.name == city.name && !$0.isCurrentLocation && !city.isCurrentLocation }) else { return }
        logger.info("Adding city: \(city.name)")
        cities.append(city)
        locationUnavailable = false
        saveCities()
        fetchForecast(for: city)
    }

    func removeCity(_ city: CityEntity) {
        guard !city.isCurrentLocation else { return }
        cities.removeAll { $0.id == city.id }
        forecasts.removeValue(forKey: city.id)
        saveCities()
        if selectedCityIndex >= cities.count {
            selectedCityIndex = max(0, cities.count - 1)
        }
    }

    func forecast(for city: CityEntity) -> ForecastEntity? {
        forecasts[city.id]
    }

    // MARK: - Private Methods
    private func handleLocationUnavailable() {
        guard cities.isEmpty else {
            logger.info("handleLocationUnavailable called but cities not empty (\(self.cities.count)), ignoring")
            return
        }
        logger.warning("Setting locationUnavailable = true")
        locationUnavailable = true
    }

    private func handleLocationUpdate(latitude: Double, longitude: Double) {
        logger.info("handleLocationUpdate: \(latitude), \(longitude)")
        let locationCity = CityEntity(
            id: "current_location",
            name: locationManager.cityName.isEmpty ? "My Location" : locationManager.cityName,
            region: "",
            country: "",
            latitude: latitude,
            longitude: longitude,
            isCurrentLocation: true
        )

        if let index = cities.firstIndex(where: { $0.isCurrentLocation }) {
            cities[index] = locationCity
        } else {
            cities.insert(locationCity, at: 0)
        }

        locationUnavailable = false
        fetchForecast(for: locationCity)
    }

    private func loadSavedCities() {
        logger.info("Loading saved cities...")
        cityRepository.getSavedCities()
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    logger.error("Failed to load cities: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] cities in
                logger.info("Loaded \(cities.count) saved cities")
                guard let self = self else { return }
                for city in cities {
                    if !self.cities.contains(where: { $0.id == city.id }) {
                        self.cities.append(city)
                        self.fetchForecast(for: city)
                    }
                }
            }
            .store(in: &cancellables)
    }

    private func saveCities() {
        let nonLocationCities = cities.filter { !$0.isCurrentLocation }
        cityRepository.reorderCities(nonLocationCities)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    private func fetchForecast(for city: CityEntity) {
        logger.info("Fetching forecast for: \(city.name) (query: \(city.query))")
        isLoading = true
        errorMessage = nil

        getForecastUseCase.execute(query: city.query, days: 7)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    logger.error("Forecast fetch FAILED for \(city.name): \(error.localizedDescription)")
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] forecast in
                logger.info("Forecast received for \(city.name): \(forecast.current.tempC)°C, \(forecast.current.conditionText)")
                self?.forecasts[city.id] = forecast
                // Update widget data for the first city
                if city.id == self?.cities.first?.id {
                    WidgetDataService.shared.updateWidgetData(forecast: forecast)
                }
            }
            .store(in: &cancellables)
    }
}
