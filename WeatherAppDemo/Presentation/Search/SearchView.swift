import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: SearchViewModel
    @ObservedObject var weatherViewModel: WeatherViewModel
    @Environment(\.dismiss) private var dismiss

    let onCityAdded: () -> Void

    @FocusState private var isSearchFocused: Bool
    @State private var appear = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search results
                    if viewModel.isSearching {
                        VStack(spacing: 16) {
                            Spacer()
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Searching...")
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    } else if viewModel.searchResults.isEmpty && !viewModel.searchText.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundStyle(.secondary)
                            Text("No results found")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                            Text("Try a different city name")
                                .font(.subheadline)
                                .foregroundStyle(.tertiary)
                            Spacer()
                        }
                    } else if !viewModel.searchResults.isEmpty {
                        List {
                            ForEach(viewModel.searchResults) { result in
                                SearchResultRow(result: result) {
                                    selectCity(result)
                                }
                                .listRowBackground(Color(.secondarySystemGroupedBackground))
                                .opacity(appear ? 1 : 0)
                                .animation(.easeOut(duration: 0.3), value: appear)
                            }
                        }
                        .listStyle(.insetGrouped)
                    } else {
                        VStack(spacing: 20) {
                            Spacer()
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundStyle(.tertiary)
                            Text("Search for a city")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                            Text("Enter a city name to see weather information")
                                .font(.subheadline)
                                .foregroundStyle(.tertiary)
                                .multilineTextAlignment(.center)
                            Spacer()
                        }
                        .padding()
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding()
                    }
                }
            }
            .navigationTitle("Search City")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchText, prompt: "Search for a city or airport")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onChange(of: viewModel.searchResults) {
                withAnimation {
                    appear = true
                }
            }
        }
    }

    private func selectCity(_ result: SearchResultEntity) {
        viewModel.selectCity(result, weatherVM: weatherViewModel)
        onCityAdded()
        dismiss()
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    let result: SearchResultEntity
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.name)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)

                    Text("\(result.region), \(result.country)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.blue)
            }
            .padding(.vertical, 4)
        }
    }
}
