import SwiftUI

struct ContentView: View {
    @StateObject private var weatherViewModel = DIContainer.shared.resolve(WeatherViewModel.self)

    var body: some View {
        WeatherView(viewModel: weatherViewModel)
            .ignoresSafeArea()
            .statusBarHidden(false)
    }
}

#Preview {
    ContentView()
}
