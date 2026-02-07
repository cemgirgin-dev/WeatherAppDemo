import Foundation

// MARK: - Current Weather Response
struct CurrentWeatherResponseDTO: Codable {
    let location: LocationDTO
    let current: CurrentDTO
}

// MARK: - Forecast Response
struct ForecastResponseDTO: Codable {
    let location: LocationDTO
    let current: CurrentDTO
    let forecast: ForecastDTO
}

// MARK: - Search Response
struct SearchResultDTO: Codable {
    let id: Int
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let url: String
}

// MARK: - Location
struct LocationDTO: Codable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let tzId: String?
    let localtimeEpoch: Int?
    let localtime: String?

    enum CodingKeys: String, CodingKey {
        case name, region, country, lat, lon
        case tzId = "tz_id"
        case localtimeEpoch = "localtime_epoch"
        case localtime
    }
}

// MARK: - Current
struct CurrentDTO: Codable {
    let lastUpdatedEpoch: Int?
    let lastUpdated: String?
    let tempC: Double
    let tempF: Double
    let isDay: Int
    let condition: ConditionDTO
    let windMph: Double
    let windKph: Double
    let windDegree: Int
    let windDir: String
    let pressureMb: Double
    let pressureIn: Double
    let precipMm: Double
    let precipIn: Double
    let humidity: Int
    let cloud: Int
    let feelslikeC: Double
    let feelslikeF: Double
    let windchillC: Double?
    let windchillF: Double?
    let heatindexC: Double?
    let heatindexF: Double?
    let dewpointC: Double?
    let dewpointF: Double?
    let visKm: Double
    let visMiles: Double
    let uv: Double
    let gustMph: Double
    let gustKph: Double

    enum CodingKeys: String, CodingKey {
        case lastUpdatedEpoch = "last_updated_epoch"
        case lastUpdated = "last_updated"
        case tempC = "temp_c"
        case tempF = "temp_f"
        case isDay = "is_day"
        case condition
        case windMph = "wind_mph"
        case windKph = "wind_kph"
        case windDegree = "wind_degree"
        case windDir = "wind_dir"
        case pressureMb = "pressure_mb"
        case pressureIn = "pressure_in"
        case precipMm = "precip_mm"
        case precipIn = "precip_in"
        case humidity, cloud
        case feelslikeC = "feelslike_c"
        case feelslikeF = "feelslike_f"
        case windchillC = "windchill_c"
        case windchillF = "windchill_f"
        case heatindexC = "heatindex_c"
        case heatindexF = "heatindex_f"
        case dewpointC = "dewpoint_c"
        case dewpointF = "dewpoint_f"
        case visKm = "vis_km"
        case visMiles = "vis_miles"
        case uv
        case gustMph = "gust_mph"
        case gustKph = "gust_kph"
    }
}

// MARK: - Condition
struct ConditionDTO: Codable {
    let text: String
    let icon: String
    let code: Int
}

// MARK: - Forecast
struct ForecastDTO: Codable {
    let forecastday: [ForecastDayDTO]
}

struct ForecastDayDTO: Codable {
    let date: String
    let dateEpoch: Int
    let day: DayDTO
    let astro: AstroDTO
    let hour: [HourDTO]

    enum CodingKeys: String, CodingKey {
        case date
        case dateEpoch = "date_epoch"
        case day, astro, hour
    }
}

struct DayDTO: Codable {
    let maxtempC: Double
    let maxtempF: Double
    let mintempC: Double
    let mintempF: Double
    let avgtempC: Double
    let avgtempF: Double
    let maxwindMph: Double
    let maxwindKph: Double
    let totalprecipMm: Double
    let totalprecipIn: Double
    let totalsnowCm: Double?
    let avgvisKm: Double
    let avgvisMiles: Double
    let avghumidity: Double
    let dailyWillItRain: Int
    let dailyChanceOfRain: Int
    let dailyWillItSnow: Int
    let dailyChanceOfSnow: Int
    let condition: ConditionDTO
    let uv: Double

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case maxtempF = "maxtemp_f"
        case mintempC = "mintemp_c"
        case mintempF = "mintemp_f"
        case avgtempC = "avgtemp_c"
        case avgtempF = "avgtemp_f"
        case maxwindMph = "maxwind_mph"
        case maxwindKph = "maxwind_kph"
        case totalprecipMm = "totalprecip_mm"
        case totalprecipIn = "totalprecip_in"
        case totalsnowCm = "totalsnow_cm"
        case avgvisKm = "avgvis_km"
        case avgvisMiles = "avgvis_miles"
        case avghumidity
        case dailyWillItRain = "daily_will_it_rain"
        case dailyChanceOfRain = "daily_chance_of_rain"
        case dailyWillItSnow = "daily_will_it_snow"
        case dailyChanceOfSnow = "daily_chance_of_snow"
        case condition, uv
    }
}

struct AstroDTO: Codable {
    let sunrise: String
    let sunset: String
    let moonrise: String
    let moonset: String
    let moonPhase: String?
    let moonIllumination: Int?

    enum CodingKeys: String, CodingKey {
        case sunrise, sunset, moonrise, moonset
        case moonPhase = "moon_phase"
        case moonIllumination = "moon_illumination"
    }
}

struct HourDTO: Codable {
    let timeEpoch: Int
    let time: String
    let tempC: Double
    let tempF: Double
    let isDay: Int
    let condition: ConditionDTO
    let windMph: Double
    let windKph: Double
    let windDegree: Int
    let windDir: String
    let pressureMb: Double
    let humidity: Int
    let cloud: Int
    let feelslikeC: Double
    let feelslikeF: Double
    let windchillC: Double?
    let heatindexC: Double?
    let dewpointC: Double?
    let willItRain: Int
    let chanceOfRain: Int
    let willItSnow: Int
    let chanceOfSnow: Int
    let visKm: Double
    let gustMph: Double
    let gustKph: Double
    let uv: Double
    let precipMm: Double?

    enum CodingKeys: String, CodingKey {
        case timeEpoch = "time_epoch"
        case time
        case tempC = "temp_c"
        case tempF = "temp_f"
        case isDay = "is_day"
        case condition
        case windMph = "wind_mph"
        case windKph = "wind_kph"
        case windDegree = "wind_degree"
        case windDir = "wind_dir"
        case pressureMb = "pressure_mb"
        case humidity, cloud
        case feelslikeC = "feelslike_c"
        case feelslikeF = "feelslike_f"
        case windchillC = "windchill_c"
        case heatindexC = "heatindex_c"
        case dewpointC = "dewpoint_c"
        case willItRain = "will_it_rain"
        case chanceOfRain = "chance_of_rain"
        case willItSnow = "will_it_snow"
        case chanceOfSnow = "chance_of_snow"
        case visKm = "vis_km"
        case gustMph = "gust_mph"
        case gustKph = "gust_kph"
        case uv
        case precipMm = "precip_mm"
    }
}

// MARK: - DTO to Entity Mappers
extension CurrentWeatherResponseDTO {
    func toEntity() -> WeatherEntity {
        WeatherEntity(
            id: "\(location.lat),\(location.lon)",
            cityName: location.name,
            region: location.region,
            country: location.country,
            latitude: location.lat,
            longitude: location.lon,
            tempC: current.tempC,
            tempF: current.tempF,
            feelsLikeC: current.feelslikeC,
            feelsLikeF: current.feelslikeF,
            conditionText: current.condition.text,
            conditionCode: current.condition.code,
            conditionIcon: current.condition.icon,
            windKph: current.windKph,
            windDir: current.windDir,
            humidity: current.humidity,
            cloud: current.cloud,
            uv: current.uv,
            visibility: current.visKm,
            pressure: current.pressureMb,
            precipMM: current.precipMm,
            isDay: current.isDay == 1,
            lastUpdated: current.lastUpdated ?? ""
        )
    }
}

extension ForecastResponseDTO {
    func toEntity() -> ForecastEntity {
        let currentEntity = WeatherEntity(
            id: "\(location.lat),\(location.lon)",
            cityName: location.name,
            region: location.region,
            country: location.country,
            latitude: location.lat,
            longitude: location.lon,
            tempC: current.tempC,
            tempF: current.tempF,
            feelsLikeC: current.feelslikeC,
            feelsLikeF: current.feelslikeF,
            conditionText: current.condition.text,
            conditionCode: current.condition.code,
            conditionIcon: current.condition.icon,
            windKph: current.windKph,
            windDir: current.windDir,
            humidity: current.humidity,
            cloud: current.cloud,
            uv: current.uv,
            visibility: current.visKm,
            pressure: current.pressureMb,
            precipMM: current.precipMm,
            isDay: current.isDay == 1,
            lastUpdated: current.lastUpdated ?? ""
        )

        let forecastDays = forecast.forecastday.map { day in
            ForecastDayEntity(
                date: day.date,
                maxTempC: day.day.maxtempC,
                minTempC: day.day.mintempC,
                avgTempC: day.day.avgtempC,
                conditionText: day.day.condition.text,
                conditionCode: day.day.condition.code,
                conditionIcon: day.day.condition.icon,
                maxWindKph: day.day.maxwindKph,
                totalPrecipMM: day.day.totalprecipMm,
                avgHumidity: day.day.avghumidity,
                dailyChanceOfRain: day.day.dailyChanceOfRain,
                dailyChanceOfSnow: day.day.dailyChanceOfSnow,
                uv: day.day.uv,
                sunrise: day.astro.sunrise,
                sunset: day.astro.sunset
            )
        }

        let allHours = forecast.forecastday.flatMap { day in
            day.hour.map { hour in
                HourlyForecastEntity(
                    time: hour.time,
                    tempC: hour.tempC,
                    conditionText: hour.condition.text,
                    conditionCode: hour.condition.code,
                    conditionIcon: hour.condition.icon,
                    isDay: hour.isDay == 1,
                    chanceOfRain: hour.chanceOfRain,
                    windKph: hour.windKph,
                    humidity: hour.humidity
                )
            }
        }

        return ForecastEntity(
            cityName: location.name,
            region: location.region,
            country: location.country,
            latitude: location.lat,
            longitude: location.lon,
            current: currentEntity,
            forecastDays: forecastDays,
            hourlyForecast: allHours
        )
    }
}

extension SearchResultDTO {
    func toEntity() -> SearchResultEntity {
        SearchResultEntity(
            id: id,
            name: name,
            region: region,
            country: country,
            latitude: lat,
            longitude: lon
        )
    }
}
