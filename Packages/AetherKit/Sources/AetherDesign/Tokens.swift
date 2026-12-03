import AppKit
import SwiftUI

/// Color tokens from the plan's design language. Each one adapts to light and dark mode.
public enum AetherColor {
    public static let bgBase = dynamic(dark: 0x0A0A0A, light: 0xFFFFFF)
    public static let bgSubtle = dynamic(dark: 0x111111, light: 0xFAFAFA)
    public static let bgElevated = dynamic(dark: 0x171717, light: 0xFFFFFF)
    public static let bgHover = dynamic(dark: 0x1F1F1F, light: 0xF2F2F2)
    public static let borderHairline = dynamic(dark: 0x262626, light: 0xEAEAEA)
    public static let borderStrong = dynamic(dark: 0x3A3A3A, light: 0xD4D4D4)
    public static let textPrimary = dynamic(dark: 0xEDEDED, light: 0x171717)
    public static let textSecondary = dynamic(dark: 0xA1A1A1, light: 0x666666)
    public static let textTertiary = dynamic(dark: 0x707070, light: 0x8F8F8F)
    public static let accent = dynamic(dark: 0x6E79D6, light: 0x5E6AD2)
    public static let success = dynamic(dark: 0x46A758, light: 0x2F8A43)
    public static let danger = dynamic(dark: 0xE5484D, light: 0xD93036)

    static func dynamic(dark: UInt32, light: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }
}

public enum AetherSpacing {
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
}

public enum AetherRadius {
    public static let chip: CGFloat = 4
    public static let control: CGFloat = 6
    public static let card: CGFloat = 8
    public static let panel: CGFloat = 12
}

/// Geist is bundled in the app target (M4). Until then this falls back to the system font.
public enum AetherFont {
    public static func ui(_ size: CGFloat = 13, weight: Font.Weight = .regular) -> Font {
        .custom("Geist", size: size).weight(weight)
    }

    public static func mono(_ size: CGFloat = 11) -> Font {
        .custom("Geist Mono", size: size).weight(.medium)
    }
}

extension NSColor {
    convenience init(hex: UInt32) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
