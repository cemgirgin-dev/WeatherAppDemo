import Foundation
import Combine

protocol CityRepositoryProtocol {
    func getSavedCities() -> AnyPublisher<[CityEntity], Error>
    func saveCity(_ city: CityEntity) -> AnyPublisher<Void, Error>
    func removeCity(_ city: CityEntity) -> AnyPublisher<Void, Error>
    func reorderCities(_ cities: [CityEntity]) -> AnyPublisher<Void, Error>
}
