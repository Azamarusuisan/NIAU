import SwiftUI

// MARK: - Color System

extension Color {
    static let niauAccent = Color(red: 139/255, green: 115/255, blue: 85/255)        // #8b7355
    static let niauAccentLight = Color(red: 196/255, green: 181/255, blue: 160/255)   // #c4b5a0
    static let niauAccentBg = Color(red: 248/255, green: 246/255, blue: 243/255)      // #f8f6f3
    static let niauBackground = Color(red: 250/255, green: 250/255, blue: 250/255)    // #fafafa
    static let niauMuted = Color(red: 245/255, green: 245/255, blue: 245/255)         // #f5f5f5
    static let niauMutedForeground = Color(red: 115/255, green: 115/255, blue: 115/255) // #737373
    static let niauBorder = Color(red: 229/255, green: 229/255, blue: 229/255)        // #e5e5e5
    static let niauForeground = Color(red: 26/255, green: 26/255, blue: 26/255)       // #1a1a1a
}

// MARK: - Typography

struct NIAUFont {
    static func heading1() -> Font { .system(size: 32, weight: .bold, design: .default) }
    static func heading2() -> Font { .system(size: 24, weight: .bold, design: .default) }
    static func heading3() -> Font { .system(size: 18, weight: .semibold, design: .default) }
    static func body() -> Font { .system(size: 15, weight: .regular, design: .default) }
    static func bodyMedium() -> Font { .system(size: 15, weight: .medium, design: .default) }
    static func caption() -> Font { .system(size: 13, weight: .regular, design: .default) }
    static func captionMedium() -> Font { .system(size: 13, weight: .medium, design: .default) }
    static func tiny() -> Font { .system(size: 11, weight: .regular, design: .default) }
    static func label() -> Font { .system(size: 12, weight: .medium, design: .default) }
    static func overline() -> Font { .system(size: 11, weight: .medium, design: .default) }
}
