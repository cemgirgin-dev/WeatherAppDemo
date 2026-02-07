import Foundation

protocol CityStorageServiceProtocol {
    func loadCities() -> [CityEntity]
    func saveCity(_ city: CityEntity)
    func removeCity(_ city: CityEntity)
    func saveCities(_ cities: [CityEntity])
}

final class CityStorageService: CityStorageServiceProtocol {
    private let suiteName = "group.cemgirgin.WeatherAppDemo"
    private let citiesKey = "saved_cities"
    private lazy var _userDefaults: UserDefaults = {
        if let shared = UserDefaults(suiteName: suiteName) {
            // Test if it's actually writable
            let testKey = "__storage_test__"
            shared.set(true, forKey: testKey)
            if shared.bool(forKey: testKey) {
                shared.removeObject(forKey: testKey)
                return shared
            }
        }
        return .standard
    }()

    private var userDefaults: UserDefaults { _userDefaults }

    func loadCities() -> [CityEntity] {
        guard let data = userDefaults.data(forKey: citiesKey),
              let cities = try? JSONDecoder().decode([CityEntity].self, from: data) else {
            return []
        }
        return cities
    }

    func saveCity(_ city: CityEntity) {
        var cities = loadCities()
        if !cities.contains(where: { $0.name == city.name && $0.latitude == city.latitude }) {
            cities.append(city)
            saveCities(cities)
        }
    }

    func removeCity(_ city: CityEntity) {
        var cities = loadCities()
        cities.removeAll { $0.id == city.id }
        saveCities(cities)
    }

    func saveCities(_ cities: [CityEntity]) {
        if let data = try? JSONEncoder().encode(cities) {
            userDefaults.set(data, forKey: citiesKey)
        }
    }
}
