import Foundation

struct CityEntity: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let region: String
    let country: String
    let latitude: Double
    let longitude: Double
    let isCurrentLocation: Bool

    var displayName: String {
        isCurrentLocation ? "My Location" : name
    }

    var subtitle: String {
        isCurrentLocation ? name : region
    }

    var query: String {
        "\(latitude),\(longitude)"
    }

    init(id: String = UUID().uuidString, name: String, region: String, country: String,
         latitude: Double, longitude: Double, isCurrentLocation: Bool = false) {
        self.id = id
        self.name = name
        self.region = region
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
        self.isCurrentLocation = isCurrentLocation
    }
}

struct SearchResultEntity: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let region: String
    let country: String
    let latitude: Double
    let longitude: Double

    var displayText: String {
        "\(name), \(region), \(country)"
    }

    func toCityEntity() -> CityEntity {
        CityEntity(
            name: name,
            region: region,
            country: country,
            latitude: latitude,
            longitude: longitude,
            isCurrentLocation: false
        )
    }
}
