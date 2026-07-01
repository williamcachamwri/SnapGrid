import Foundation

/// The appearance mode selected by the user.
public enum AppearanceMode: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        }
    }

    public var systemImage: String {
        switch self {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max.fill"
        case .dark:
            return "moon.fill"
        }
    }
}

/// Update channel surfaced in the Updates tab.
public enum UpdateChannel: String, CaseIterable, Codable, Identifiable {
    case stable
    case beta

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .stable:
            return "Stable"
        case .beta:
            return "Beta"
        }
    }
}

/// Available interface languages. The picker is functional even though the app
/// ships English-only; adding a Localizable strings file later is enough.
public enum AppLanguage: String, CaseIterable, Codable, Identifiable {
    case system
    case english
    case vietnamese

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .system:
            return "System"
        case .english:
            return "English"
        case .vietnamese:
            return "Tiếng Việt"
        }
    }
}

/// A plain value-type snapshot of every user-facing preference. Storage and UI
/// binding is handled by `SettingsStore`; this struct keeps defaults testable.
public struct AppPreferences: Codable, Equatable {
    public var launchAtLogin: Bool
    public var playSounds: Bool
    public var appearance: AppearanceMode
    public var language: AppLanguage
    public var snapAnimation: Bool
    public var snapGap: Int
    public var ignoreMinimized: Bool
    public var restorePreviousFrame: Bool
    public var debugLogging: Bool
    public var autoCheckUpdates: Bool
    public var updateChannel: UpdateChannel
    public var enabledLayouts: Set<SnapAction>

    public init(
        launchAtLogin: Bool = false,
        playSounds: Bool = true,
        appearance: AppearanceMode = .system,
        language: AppLanguage = .system,
        snapAnimation: Bool = false,
        snapGap: Int = 0,
        ignoreMinimized: Bool = false,
        restorePreviousFrame: Bool = true,
        debugLogging: Bool = false,
        autoCheckUpdates: Bool = true,
        updateChannel: UpdateChannel = .stable,
        enabledLayouts: Set<SnapAction> = .allLayouts
    ) {
        self.launchAtLogin = launchAtLogin
        self.playSounds = playSounds
        self.appearance = appearance
        self.language = language
        self.snapAnimation = snapAnimation
        self.snapGap = snapGap
        self.ignoreMinimized = ignoreMinimized
        self.restorePreviousFrame = restorePreviousFrame
        self.debugLogging = debugLogging
        self.autoCheckUpdates = autoCheckUpdates
        self.updateChannel = updateChannel
        self.enabledLayouts = enabledLayouts
    }

    /// Convert the integer gap into the CGFloat used by the layout engine.
    public var snapGapPoints: CGFloat {
        CGFloat(max(0, min(snapGap, 24)))
    }

    public func snappingPreferences() -> SnappingPreferences {
        SnappingPreferences(
            snapGap: snapGapPoints,
            snapAnimation: snapAnimation,
            ignoreMinimized: ignoreMinimized,
            restorePreviousFrame: restorePreviousFrame
        )
    }

    public func isLayoutEnabled(_ action: SnapAction) -> Bool {
        enabledLayouts.contains(action)
    }
}

public extension Set where Element == SnapAction {
    /// All layout actions enabled by default (every action except `restore`).
    static var allLayouts: Set<SnapAction> {
        Set(SnapAction.allCases.filter { $0.isLayout })
    }
}
