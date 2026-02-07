import Foundation
import Combine

final class WeatherRepositoryImpl: WeatherRepositoryProtocol {
    private let apiService: WeatherAPIServiceProtocol

    init(apiService: WeatherAPIServiceProtocol) {
        self.apiService = apiService
    }

    func getCurrentWeather(query: String) -> AnyPublisher<WeatherEntity, Error> {
        apiService.fetchCurrentWeather(query: query)
            .map { $0.toEntity() }
            .eraseToAnyPublisher()
    }

    func getForecast(query: String, days: Int) -> AnyPublisher<ForecastEntity, Error> {
        apiService.fetchForecast(query: query, days: days)
            .map { $0.toEntity() }
            .eraseToAnyPublisher()
    }

    func searchCity(query: String) -> AnyPublisher<[SearchResultEntity], Error> {
        apiService.searchCities(query: query)
            .map { $0.map { $0.toEntity() } }
            .eraseToAnyPublisher()
    }
}
