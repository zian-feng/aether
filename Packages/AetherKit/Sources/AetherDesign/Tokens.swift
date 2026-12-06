import AppKit
import SwiftUI

/// Vercel Geist color palette — each token adapts to light and dark mode.
public enum AetherColor {
    public static let bgBase         = dynamic(dark: 0x0A0A0A, light: 0xFFFFFF)
    public static let bgSubtle       = dynamic(dark: 0x111111, light: 0xFAFAFA)
    public static let bgElevated     = dynamic(dark: 0x1A1A1A, light: 0xFFFFFF)
    public static let bgHover        = dynamic(dark: 0x2E2E2E, light: 0xEBEBEB)
    public static let borderHairline = dynamic(dark: 0x333333, light: 0xEAEAEA)
    public static let borderStrong   = dynamic(dark: 0x454545, light: 0xCCCCCC)
    public static let textPrimary    = dynamic(dark: 0xEDEDED, light: 0x111111)
    public static let textSecondary  = dynamic(dark: 0x888888, light: 0x666666)
    public static let textTertiary   = dynamic(dark: 0x666666, light: 0x888888)
    public static let accent         = dynamic(dark: 0x6E79D6, light: 0x5E6AD2)
    public static let success        = dynamic(dark: 0x3DD68C, light: 0x1A7F4B)
    public static let danger         = dynamic(dark: 0xFF4444, light: 0xE00000)

    static func dynamic(dark: UInt32, light: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }
}

/// 4 pt grid — matches Geist spacing scale.
public enum AetherSpacing {
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
}

/// Geist uses 4 / 6 / 8 — panel matches the card radius for a tighter feel.
public enum AetherRadius {
    public static let chip: CGFloat = 4
    public static let control: CGFloat = 6
    public static let card: CGFloat = 8
    public static let panel: CGFloat = 8
}

/// Geist Sans (ui) + Geist Mono. Add font files to Aether/Resources/Fonts/ and set
/// ATSApplicationFontsPath = Fonts in the target's custom Info.plist keys to activate them.
/// Falls back to SF Pro / SF Mono until the files are bundled.
public enum AetherFont {
    public static func ui(_ size: CGFloat = 14, weight: Font.Weight = .regular) -> Font {
        .custom("Geist", size: size).weight(weight)
    }

    public static func mono(_ size: CGFloat = 12) -> Font {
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
