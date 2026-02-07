import Foundation
import Combine

final class CityRepositoryImpl: CityRepositoryProtocol {
    private let storageService: CityStorageServiceProtocol

    init(storageService: CityStorageServiceProtocol) {
        self.storageService = storageService
    }

    func getSavedCities() -> AnyPublisher<[CityEntity], Error> {
        Just(storageService.loadCities())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func saveCity(_ city: CityEntity) -> AnyPublisher<Void, Error> {
        Just(storageService.saveCity(city))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func removeCity(_ city: CityEntity) -> AnyPublisher<Void, Error> {
        Just(storageService.removeCity(city))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func reorderCities(_ cities: [CityEntity]) -> AnyPublisher<Void, Error> {
        Just(storageService.saveCities(cities))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}
