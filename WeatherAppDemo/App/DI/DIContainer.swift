import Foundation
import Swinject

final class DIContainer {
    static let shared = DIContainer()
    let container: Container

    private init() {
        container = Container()
        registerServices()
        registerRepositories()
        registerUseCases()
        registerViewModels()
    }

    private func registerServices() {
        container.register(WeatherAPIServiceProtocol.self) { _ in
            WeatherAPIService()
        }.inObjectScope(.container)

        container.register(CityStorageServiceProtocol.self) { _ in
            CityStorageService()
        }.inObjectScope(.container)

        container.register(LocationManager.self) { _ in
            LocationManager()
        }.inObjectScope(.container)
    }

    private func registerRepositories() {
        container.register(WeatherRepositoryProtocol.self) { resolver in
            WeatherRepositoryImpl(
                apiService: resolver.resolve(WeatherAPIServiceProtocol.self)!
            )
        }.inObjectScope(.container)

        container.register(CityRepositoryProtocol.self) { resolver in
            CityRepositoryImpl(
                storageService: resolver.resolve(CityStorageServiceProtocol.self)!
            )
        }.inObjectScope(.container)
    }

    private func registerUseCases() {
        container.register(GetCurrentWeatherUseCaseProtocol.self) { resolver in
            GetCurrentWeatherUseCase(
                repository: resolver.resolve(WeatherRepositoryProtocol.self)!
            )
        }

        container.register(GetForecastUseCaseProtocol.self) { resolver in
            GetForecastUseCase(
                repository: resolver.resolve(WeatherRepositoryProtocol.self)!
            )
        }

        container.register(SearchCityUseCaseProtocol.self) { resolver in
            SearchCityUseCase(
                repository: resolver.resolve(WeatherRepositoryProtocol.self)!
            )
        }
    }

    private func registerViewModels() {
        container.register(WeatherViewModel.self) { resolver in
            WeatherViewModel(
                getForecastUseCase: resolver.resolve(GetForecastUseCaseProtocol.self)!,
                cityRepository: resolver.resolve(CityRepositoryProtocol.self)!,
                locationManager: resolver.resolve(LocationManager.self)!
            )
        }

        container.register(CityListViewModel.self) { resolver in
            CityListViewModel(
                getCurrentWeatherUseCase: resolver.resolve(GetCurrentWeatherUseCaseProtocol.self)!,
                cityRepository: resolver.resolve(CityRepositoryProtocol.self)!,
                locationManager: resolver.resolve(LocationManager.self)!
            )
        }

        container.register(SearchViewModel.self) { resolver in
            SearchViewModel(
                searchCityUseCase: resolver.resolve(SearchCityUseCaseProtocol.self)!,
                cityRepository: resolver.resolve(CityRepositoryProtocol.self)!
            )
        }
    }

    func resolve<T>(_ type: T.Type) -> T {
        container.resolve(type)!
    }
}
