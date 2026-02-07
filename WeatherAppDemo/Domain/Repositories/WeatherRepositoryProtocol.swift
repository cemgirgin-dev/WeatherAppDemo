import Foundation
import Combine

protocol WeatherRepositoryProtocol {
    func getCurrentWeather(query: String) -> AnyPublisher<WeatherEntity, Error>
    func getForecast(query: String, days: Int) -> AnyPublisher<ForecastEntity, Error>
    func searchCity(query: String) -> AnyPublisher<[SearchResultEntity], Error>
}
