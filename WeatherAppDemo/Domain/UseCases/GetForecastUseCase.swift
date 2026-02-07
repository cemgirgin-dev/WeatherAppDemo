import Foundation
import Combine

protocol GetForecastUseCaseProtocol {
    func execute(query: String, days: Int) -> AnyPublisher<ForecastEntity, Error>
}

final class GetForecastUseCase: GetForecastUseCaseProtocol {
    private let repository: WeatherRepositoryProtocol

    init(repository: WeatherRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String, days: Int = 7) -> AnyPublisher<ForecastEntity, Error> {
        repository.getForecast(query: query, days: days)
    }
}
