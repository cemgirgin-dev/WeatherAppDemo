import Foundation
import Combine

final class CityListViewModel: ObservableObject {
    @Published var cities: [CityEntity] = []
    @Published var cityWeather: [String: WeatherEntity] = [:]
    @Published var isLoading = false
    @Published var showSearch = false

    private let getCurrentWeatherUseCase: GetCurrentWeatherUseCaseProtocol
    private let cityRepository: CityRepositoryProtocol
    private let locationManager: LocationManager
    private var cancellables = Set<AnyCancellable>()

    init(getCurrentWeatherUseCase: GetCurrentWeatherUseCaseProtocol,
         cityRepository: CityRepositoryProtocol,
         locationManager: LocationManager) {
        self.getCurrentWeatherUseCase = getCurrentWeatherUseCase
        self.cityRepository = cityRepository
        self.locationManager = locationManager
    }

    func loadCities(from weatherVM: WeatherViewModel) {
        cities = weatherVM.cities
        for city in cities {
            if let forecast = weatherVM.forecast(for: city) {
                cityWeather[city.id] = forecast.current
            }
        }
    }

    func conditionType(for city: CityEntity) -> WeatherConditionType {
        guard let weather = cityWeather[city.id] else { return .sunny }
        return WeatherConditionMapper.mapConditionCode(weather.conditionCode, isDay: weather.isDay)
    }

    func removeCity(_ city: CityEntity, from weatherVM: WeatherViewModel) {
        weatherVM.removeCity(city)
        cities = weatherVM.cities
    }
}
