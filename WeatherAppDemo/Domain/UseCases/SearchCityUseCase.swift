import Foundation
import Combine

protocol SearchCityUseCaseProtocol {
    func execute(query: String) -> AnyPublisher<[SearchResultEntity], Error>
}

final class SearchCityUseCase: SearchCityUseCaseProtocol {
    private let repository: WeatherRepositoryProtocol

    init(repository: WeatherRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String) -> AnyPublisher<[SearchResultEntity], Error> {
        repository.searchCity(query: query)
    }
}
