import SwiftUI

// MARK: - View Extensions
extension View {
    func glassBackground(cornerRadius: CGFloat = 16) -> some View {
        self
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    func weatherCardStyle() -> some View {
        self
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Date Extensions
extension Date {
    var hourString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        return formatter.string(from: self).lowercased()
    }

    var dayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: self)
    }
}

// MARK: - Color Extensions
extension Color {
    static let weatherBlue = Color(red: 0.15, green: 0.5, blue: 0.95)
    static let weatherDarkBlue = Color(red: 0.05, green: 0.05, blue: 0.2)
    static let weatherGray = Color(red: 0.45, green: 0.5, blue: 0.6)
}

// MARK: - Double Extensions
extension Double {
    var temperatureString: String {
        "\(Int(self))°"
    }
}
