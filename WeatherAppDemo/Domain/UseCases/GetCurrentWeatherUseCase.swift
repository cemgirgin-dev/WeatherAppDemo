import Foundation
import Combine

protocol GetCurrentWeatherUseCaseProtocol {
    func execute(query: String) -> AnyPublisher<WeatherEntity, Error>
}

final class GetCurrentWeatherUseCase: GetCurrentWeatherUseCaseProtocol {
    private let repository: WeatherRepositoryProtocol

    init(repository: WeatherRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String) -> AnyPublisher<WeatherEntity, Error> {
        repository.getCurrentWeather(query: query)
    }
}
