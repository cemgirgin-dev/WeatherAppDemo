import Foundation
import Combine

final class SearchViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var searchResults: [SearchResultEntity] = []
    @Published var isSearching = false
    @Published var errorMessage: String?

    private let searchCityUseCase: SearchCityUseCaseProtocol
    private let cityRepository: CityRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var searchCancellable: AnyCancellable?

    init(searchCityUseCase: SearchCityUseCaseProtocol,
         cityRepository: CityRepositoryProtocol) {
        self.searchCityUseCase = searchCityUseCase
        self.cityRepository = cityRepository
        setupSearch()
    }

    private func setupSearch() {
        searchCancellable = $searchText
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                if query.count >= 2 {
                    self?.performSearch(query: query)
                } else {
                    self?.searchResults = []
                }
            }
    }

    private func performSearch(query: String) {
        isSearching = true
        errorMessage = nil

        searchCityUseCase.execute(query: query)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSearching = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] results in
                self?.searchResults = results
            }
            .store(in: &cancellables)
    }

    func selectCity(_ result: SearchResultEntity, weatherVM: WeatherViewModel) {
        let city = result.toCityEntity()
        weatherVM.addCity(city)
    }

    func clearSearch() {
        searchText = ""
        searchResults = []
    }
}
