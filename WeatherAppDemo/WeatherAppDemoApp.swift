import SwiftUI

@main
struct WeatherAppDemoApp: App {
    private let container = DIContainer.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
