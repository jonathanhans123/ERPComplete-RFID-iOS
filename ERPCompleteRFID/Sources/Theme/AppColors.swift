import SwiftUI

/// Mirror of Android ui/theme/Color.kt
enum AppColors {
    static let indigoPrimary = Color(red: 0.31, green: 0.27, blue: 0.90)
    static let indigoDark = Color(red: 0.22, green: 0.19, blue: 0.64)
    static let indigoLight = Color(red: 0.51, green: 0.55, blue: 0.97)
    static let slateBackground = Color(red: 0.97, green: 0.98, blue: 0.99)
    static let slateSurface = Color.white
    static let slateMuted = Color(red: 0.39, green: 0.45, blue: 0.55)
    static let slateOnSurface = Color(red: 0.06, green: 0.09, blue: 0.16)
    static let successGreen = Color(red: 0.09, green: 0.64, blue: 0.29)
    static let errorRed = Color(red: 0.86, green: 0.15, blue: 0.15)
}

struct AppTheme {
    static func configure() {
        // SwiftUI uses environment — colors applied per-view
    }
}

extension Color {
    static var erpPrimary: Color { AppColors.indigoPrimary }
    static var erpBackground: Color { AppColors.slateBackground }
}
