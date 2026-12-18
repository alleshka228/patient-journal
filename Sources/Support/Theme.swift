import SwiftUI

/// Тёмная палитра приложения в духе системной тёмной темы iOS.
enum Theme {
    static let background = Color(red: 0.043, green: 0.043, blue: 0.051)
    static let card = Color(red: 0.110, green: 0.110, blue: 0.118)
    static let accent = Color(red: 0.039, green: 0.518, blue: 1.0)
    static let avatar = Color(red: 0.165, green: 0.208, blue: 0.310)
    static let secondaryText = Color.white.opacity(0.55)
    static let separator = Color.white.opacity(0.08)
}
