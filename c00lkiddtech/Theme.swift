import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.06, green: 0.07, blue: 0.09)
    static let accent = Color(red: 0.22, green: 0.88, blue: 0.48)
    static let accentSoft = Color(red: 0.22, green: 0.88, blue: 0.48).opacity(0.2)
    static let textPrimary = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let textSecondary = Color(red: 0.58, green: 0.62, blue: 0.68)
    static let toolbarBackground = Color(red: 0.09, green: 0.10, blue: 0.12)
    static let progressGradient = LinearGradient(
        colors: [
            Color(red: 0.12, green: 0.65, blue: 0.38),
            Color(red: 0.22, green: 0.88, blue: 0.48)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let homeURL = URL(string: "https://c00lkiddtech.live")!
}
