import Foundation

enum APIEndpoint {
    static let baseURL = "https://api.weatherapi.com/v1"
    static let apiKey = "API KEY HERE " // Replace with your WeatherAPI.com key

    case current(query: String)
    case forecast(query: String, days: Int)
    case search(query: String)

    var url: URL? {
        var components = URLComponents(string: APIEndpoint.baseURL + path)
        components?.queryItems = queryItems
        return components?.url
    }

    private var path: String {
        switch self {
        case .current: return "/current.json"
        case .forecast: return "/forecast.json"
        case .search: return "/search.json"
        }
    }

    private var queryItems: [URLQueryItem] {
        var items = [
            URLQueryItem(name: "key", value: APIEndpoint.apiKey)
        ]

        switch self {
        case .current(let query):
            items.append(URLQueryItem(name: "q", value: query))
            items.append(URLQueryItem(name: "aqi", value: "no"))
        case .forecast(let query, let days):
            items.append(URLQueryItem(name: "q", value: query))
            items.append(URLQueryItem(name: "days", value: "\(days)"))
            items.append(URLQueryItem(name: "aqi", value: "no"))
        case .search(let query):
            items.append(URLQueryItem(name: "q", value: query))
        }

        return items
    }
}
