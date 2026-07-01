import AppKit
import SwiftUI

/// Design tokens for the Settings window. Surfaces use dynamic NSColors so they
/// adapt to Light/Dark mode while still matching the dark utility look from the
/// reference design.
public enum AppTheme {
    public static let cornerRadius: CGFloat = 12
    public static let cardCornerRadius: CGFloat = 12
    public static let contentPadding: CGFloat = 20
    public static let rowSpacing: CGFloat = 12
}

public extension Color {
    /// Window background. Dark: near-black `#1f1f21`, Light: soft gray.
    static let sgBackground = Color(dynamic: { isDark in
        isDark
            ? NSColor(red: 0.122, green: 0.122, blue: 0.129, alpha: 1)
            : NSColor(red: 0.922, green: 0.925, blue: 0.929, alpha: 1)
    })

    /// Card background. Dark: `#2a2a2d`.
    static let sgCard = Color(dynamic: { isDark in
        isDark
            ? NSColor(red: 0.165, green: 0.165, blue: 0.176, alpha: 1)
            : NSColor.white
    })

    /// Slightly elevated secondary surface (hover / nested cards).
    static let sgCardSecondary = Color(dynamic: { isDark in
        isDark
            ? NSColor(red: 0.205, green: 0.205, blue: 0.216, alpha: 1)
            : NSColor(red: 0.961, green: 0.963, blue: 0.969, alpha: 1)
    })

    /// Subtle separators.
    static let sgSeparator = Color(dynamic: { isDark in
        NSColor.white.withAlphaComponent(0.08)
    }, fallback: {
        NSColor.black.withAlphaComponent(0.08)
    })

    /// Strong text color.
    static let sgPrimary = Color(dynamic: { isDark in
        NSColor.white
    }, fallback: {
        NSColor.labelColor
    })

    /// Secondary text color.
    static let sgSecondary = Color(dynamic: { isDark in
        NSColor.white.withAlphaComponent(0.55)
    }, fallback: {
        NSColor.secondaryLabelColor
    })

    /// Tertiary text color.
    static let sgTertiary = Color(dynamic: { isDark in
        NSColor.white.withAlphaComponent(0.35)
    }, fallback: {
        NSColor.tertiaryLabelColor
    })
}

public extension Color {
    /// Builds a SwiftUI Color from a dynamic NSColor provider.
    init(dynamic provider: @escaping (_ isDark: Bool) -> NSColor) {
        let nsColor = NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [
                .darkAqua,
                .vibrantDark,
                .accessibilityHighContrastDarkAqua,
                .accessibilityHighContrastVibrantDark,
            ]) != nil
            return provider(isDark)
        } ?? NSColor.windowBackgroundColor
        self.init(nsColor: nsColor)
    }

    /// Builds a SwiftUI Color from a dynamic provider with a light fallback.
    init(dynamic darkProvider: @escaping (_ isDark: Bool) -> NSColor, fallback lightProvider: @escaping () -> NSColor) {
        let nsColor = NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [
                .darkAqua,
                .vibrantDark,
                .accessibilityHighContrastDarkAqua,
                .accessibilityHighContrastVibrantDark,
            ]) != nil
            return isDark ? darkProvider(true) : lightProvider()
        } ?? NSColor.windowBackgroundColor
        self.init(nsColor: nsColor)
    }
}
