import Foundation
import Combine
import os.log

private let logger = Logger(subsystem: "cemgirgin.WeatherAppDemo", category: "WeatherAPI")

protocol WeatherAPIServiceProtocol {
    func fetchCurrentWeather(query: String) -> AnyPublisher<CurrentWeatherResponseDTO, Error>
    func fetchForecast(query: String, days: Int) -> AnyPublisher<ForecastResponseDTO, Error>
    func searchCities(query: String) -> AnyPublisher<[SearchResultDTO], Error>
}

final class WeatherAPIService: WeatherAPIServiceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchCurrentWeather(query: String) -> AnyPublisher<CurrentWeatherResponseDTO, Error> {
        guard let url = APIEndpoint.current(query: query).url else {
            logger.error("Invalid URL for current weather query: \(query)")
            return Fail(error: WeatherAPIError.invalidURL).eraseToAnyPublisher()
        }
        logger.info("Fetching current weather: \(url.absoluteString)")
        return fetch(url: url)
    }

    func fetchForecast(query: String, days: Int) -> AnyPublisher<ForecastResponseDTO, Error> {
        guard let url = APIEndpoint.forecast(query: query, days: days).url else {
            logger.error("Invalid URL for forecast query: \(query)")
            return Fail(error: WeatherAPIError.invalidURL).eraseToAnyPublisher()
        }
        logger.info("Fetching forecast: \(url.absoluteString)")
        return fetch(url: url)
    }

    func searchCities(query: String) -> AnyPublisher<[SearchResultDTO], Error> {
        guard let url = APIEndpoint.search(query: query).url else {
            logger.error("Invalid URL for search query: \(query)")
            return Fail(error: WeatherAPIError.invalidURL).eraseToAnyPublisher()
        }
        logger.info("Searching cities: \(url.absoluteString)")
        return fetch(url: url)
    }

    private func fetch<T: Decodable>(url: URL) -> AnyPublisher<T, Error> {
        session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    logger.error("Invalid response (not HTTP)")
                    throw WeatherAPIError.invalidResponse
                }
                logger.info("HTTP \(httpResponse.statusCode) for \(url.lastPathComponent)")
                guard (200...299).contains(httpResponse.statusCode) else {
                    if let body = String(data: data, encoding: .utf8) {
                        logger.error("Error body: \(body)")
                    }
                    if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                        throw WeatherAPIError.apiError(errorResponse.error.message)
                    }
                    throw WeatherAPIError.httpError(httpResponse.statusCode)
                }
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    logger.error("Decoding error: \(error)")
                }
                return error
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

// MARK: - Errors
enum WeatherAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case apiError(String)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response"
        case .httpError(let code): return "HTTP Error: \(code)"
        case .apiError(let message): return message
        case .decodingError: return "Failed to decode response"
        }
    }
}

struct APIErrorResponse: Codable {
    let error: APIErrorDetail
}

struct APIErrorDetail: Codable {
    let code: Int
    let message: String
}
