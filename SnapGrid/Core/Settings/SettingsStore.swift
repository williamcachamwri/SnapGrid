import Foundation
import Combine

/// Central, observable store for every user preference plus the recorded
/// shortcuts. Wraps `UserDefaults` so the rest of the app is fully decoupled
/// from storage details, and accepts a custom `UserDefaults` instance so the
/// defaults can be unit-tested in isolation.
public final class SettingsStore: ObservableObject {
    private enum Key {
        static let launchAtLogin = "launchAtLogin"
        static let playSounds = "playSounds"
        static let appearance = "appearance"
        static let language = "language"
        static let snapAnimation = "snapAnimation"
        static let snapGap = "snapGap"
        static let ignoreMinimized = "ignoreMinimized"
        static let restorePreviousFrame = "restorePreviousFrame"
        static let debugLogging = "debugLogging"
        static let autoCheckUpdates = "autoCheckUpdates"
        static let updateChannel = "updateChannel"
        static let enabledLayouts = "enabledLayouts"
        static let shortcuts = "recordedShortcuts"
        static let lastSelectedTab = "lastSelectedTab"
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        registerDefaults()
        // Load persisted values into the @Published properties.
        launchAtLogin = defaults.bool(forKey: Key.launchAtLogin)
        playSounds = defaults.object(forKey: Key.playSounds) as? Bool ?? true
        appearance = AppearanceMode(rawValue: defaults.string(forKey: Key.appearance) ?? "") ?? .system
        language = AppLanguage(rawValue: defaults.string(forKey: Key.language) ?? "") ?? .system
        snapAnimation = defaults.bool(forKey: Key.snapAnimation)
        snapGap = defaults.object(forKey: Key.snapGap) as? Int ?? 0
        ignoreMinimized = defaults.bool(forKey: Key.ignoreMinimized)
        restorePreviousFrame = defaults.object(forKey: Key.restorePreviousFrame) as? Bool ?? true
        debugLogging = defaults.bool(forKey: Key.debugLogging)
        autoCheckUpdates = defaults.object(forKey: Key.autoCheckUpdates) as? Bool ?? true
        updateChannel = UpdateChannel(rawValue: defaults.string(forKey: Key.updateChannel) ?? "") ?? .stable
        enabledLayouts = loadEnabledLayouts()
    }

    // MARK: - Observable preferences

    @Published public var launchAtLogin: Bool = false {
        didSet { defaults.set(launchAtLogin, forKey: Key.launchAtLogin); applyLaunchAtLogin() }
    }

    @Published public var playSounds: Bool = true {
        didSet { defaults.set(playSounds, forKey: Key.playSounds) }
    }

    @Published public var appearance: AppearanceMode = .system {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }

    @Published public var language: AppLanguage = .system {
        didSet { defaults.set(language.rawValue, forKey: Key.language) }
    }

    @Published public var snapAnimation: Bool = false {
        didSet { defaults.set(snapAnimation, forKey: Key.snapAnimation) }
    }

    @Published public var snapGap: Int = 0 {
        didSet { defaults.set(snapGap, forKey: Key.snapGap) }
    }

    @Published public var ignoreMinimized: Bool = false {
        didSet { defaults.set(ignoreMinimized, forKey: Key.ignoreMinimized) }
    }

    @Published public var restorePreviousFrame: Bool = true {
        didSet { defaults.set(restorePreviousFrame, forKey: Key.restorePreviousFrame) }
    }

    @Published public var debugLogging: Bool = false {
        didSet { defaults.set(debugLogging, forKey: Key.debugLogging) }
    }

    @Published public var autoCheckUpdates: Bool = true {
        didSet { defaults.set(autoCheckUpdates, forKey: Key.autoCheckUpdates) }
    }

    @Published public var updateChannel: UpdateChannel = .stable {
        didSet { defaults.set(updateChannel.rawValue, forKey: Key.updateChannel) }
    }

    @Published public var enabledLayouts: Set<SnapAction> = .allLayouts {
        didSet {
            let raw = enabledLayouts.map(\.rawValue)
            defaults.set(raw, forKey: Key.enabledLayouts)
        }
    }

    // MARK: - Shortcuts

    public func hotkey(for action: SnapAction) -> Hotkey {
        allHotkeys[action] ?? ShortcutDefinition.defaultHotkey(for: action)
    }

    public func setHotkey(_ hotkey: Hotkey?, for action: SnapAction) {
        var current = persistedHotkeys()
        if let hotkey {
            current[action] = hotkey
        } else {
            current.removeValue(forKey: action)
        }
        persist(current)
        objectWillChange.send()
    }

    public func resetShortcutsToDefaults() {
        defaults.removeObject(forKey: Key.shortcuts)
        objectWillChange.send()
    }

    /// Every action mapped to its effective hotkey (persisted override or default).
    public var allHotkeys: [SnapAction: Hotkey] {
        var merged = ShortcutDefinition.defaultShortcuts
        for (action, override) in persistedHotkeys() {
            merged[action] = override
        }
        return merged
    }

    public func persistedHotkeys() -> [SnapAction: Hotkey] {
        guard let data = defaults.data(forKey: Key.shortcuts),
              let decoded = try? JSONDecoder().decode([SnapAction: Hotkey].self, from: data)
        else {
            return [:]
        }
        return decoded
    }

    private func persist(_ hotkeys: [SnapAction: Hotkey]) {
        if let data = try? JSONEncoder().encode(hotkeys) {
            defaults.set(data, forKey: Key.shortcuts)
        }
    }

    // MARK: - Snapshots / reset

    /// A value-type snapshot of the current preferences.
    public func snapshot() -> AppPreferences {
        AppPreferences(
            launchAtLogin: launchAtLogin,
            playSounds: playSounds,
            appearance: appearance,
            language: language,
            snapAnimation: snapAnimation,
            snapGap: snapGap,
            ignoreMinimized: ignoreMinimized,
            restorePreviousFrame: restorePreviousFrame,
            debugLogging: debugLogging,
            autoCheckUpdates: autoCheckUpdates,
            updateChannel: updateChannel,
            enabledLayouts: enabledLayouts
        )
    }

    /// The preferences used by `SettingsStore.defaultPreferences`. Mirrors
    /// `AppPreferences()` so tests can assert equality.
    public static let defaultPreferences = AppPreferences()

    public func reset() {
        for key in [
            Key.launchAtLogin, Key.playSounds, Key.appearance, Key.language,
            Key.snapAnimation, Key.snapGap, Key.ignoreMinimized,
            Key.restorePreviousFrame, Key.debugLogging, Key.autoCheckUpdates,
            Key.updateChannel, Key.enabledLayouts, Key.shortcuts,
        ] {
            defaults.removeObject(forKey: key)
        }
        registerDefaults()
        launchAtLogin = false
        playSounds = true
        appearance = .system
        language = .system
        snapAnimation = false
        snapGap = 0
        ignoreMinimized = false
        restorePreviousFrame = true
        debugLogging = false
        autoCheckUpdates = true
        updateChannel = .stable
        enabledLayouts = .allLayouts
    }

    /// Exports the current preferences (including shortcuts) as a JSON blob.
    public func exportJSON() throws -> Data {
        let payload = ExportPayload(preferences: snapshot(), shortcuts: allHotkeys)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(payload)
    }

    // MARK: - Private

    private func registerDefaults() {
        defaults.register(defaults: [
            Key.launchAtLogin: false,
            Key.playSounds: true,
            Key.appearance: AppearanceMode.system.rawValue,
            Key.language: AppLanguage.system.rawValue,
            Key.snapAnimation: false,
            Key.snapGap: 0,
            Key.ignoreMinimized: false,
            Key.restorePreviousFrame: true,
            Key.debugLogging: false,
            Key.autoCheckUpdates: true,
            Key.updateChannel: UpdateChannel.stable.rawValue,
            Key.enabledLayouts: SnapAction.allCases.filter(\.isLayout).map(\.rawValue),
        ])
    }

    private func loadEnabledLayouts() -> Set<SnapAction> {
        if let raw = defaults.array(forKey: Key.enabledLayouts) as? [String], !raw.isEmpty {
            let layouts = Set(raw.compactMap(SnapAction.init(rawValue:)))
            return layouts.isEmpty ? .allLayouts : layouts
        }
        return .allLayouts
    }

    private func applyLaunchAtLogin() {
        LaunchAtLoginController.setEnabled(launchAtLogin)
    }
}

private struct ExportPayload: Codable {
    let preferences: AppPreferences
    let shortcuts: [SnapAction: Hotkey]
}
