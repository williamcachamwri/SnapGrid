import AppKit
import Combine

/// Central application coordinator. Wires the menu bar, global shortcuts, window
/// manager, Sparkle and the Settings window together.
public final class AppDelegate: NSObject, NSApplicationDelegate {
    public static let shared = AppDelegate()

    public let settings = SettingsStore()
    public let windowManager = WindowManager.shared
    public let shortcutManager = ShortcutManager.shared
    public let updater = SparkleUpdaterController.shared
    public let menuBar = MenuBarController()

    private let permissionService = AccessibilityPermissionService.shared
    private var settingsWindowController: SettingsWindowController?
    private var cancellables = Set<AnyCancellable>()
    private var didOpenSettingsOnFirstLaunch = false

    /// Captured at launch so the Settings window can default to the Permissions
    /// tab when the user has not granted accessibility yet.
    public private(set) var accessibilityGrantedAtLaunch = false

    public override init() {
        super.init()
    }

    // MARK: - NSApplicationDelegate

    public func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        accessibilityGrantedAtLaunch = permissionService.isGranted

        configureMenu()
        configureShortcuts()
        configureUpdater()
        observeSettings()

        windowManager.outcomeHandler = { [weak self] outcome in
            self?.handle(outcome)
        }
    }

    // MARK: - Setup

    private func configureMenu() {
        menuBar.onOpenSettings = { [weak self] in
            self?.showSettings()
        }
        menuBar.onCheckForUpdates = { [weak self] in
            self?.updater.checkForUpdates(nil)
        }
        menuBar.onSnap = { [weak self] action in
            self?.perform(action)
        }
        menuBar.onQuit = {
            NSApp.terminate(nil)
        }
        menuBar.install()
    }

    private func configureShortcuts() {
        shortcutManager.actionHandler = { [weak self] action in
            self?.perform(action)
        }
        reregisterShortcuts()
    }

    private func configureUpdater() {
        updater.start()
        updater.automaticallyChecksForUpdates = settings.autoCheckUpdates
    }

    private func observeSettings() {
        // Re-register hotkeys whenever shortcuts or enabled layouts change.
        settings.objectWillChange
            .debounce(for: .milliseconds(120), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.reregisterShortcuts()
                self?.updater.automaticallyChecksForUpdates = self?.settings.autoCheckUpdates ?? true
            }
            .store(in: &cancellables)
    }

    /// Rebuilds the active global hotkeys from the current settings, keeping only
    /// actions whose layout is enabled.
    public func reregisterShortcuts() {
        var hotkeys = settings.allHotkeys
        for action in Array(hotkeys.keys) {
            if action.isLayout, !settings.enabledLayouts.contains(action) {
                hotkeys[action]?.isEnabled = false
            }
        }
        shortcutManager.register(hotkeys: hotkeys)
    }

    // MARK: - Actions

    public func perform(_ action: SnapAction) {
        if action.isLayout, !settings.enabledLayouts.contains(action) {
            return
        }
        let preferences = settings.snapshot().snappingPreferences()
        windowManager.perform(action, preferences: preferences)
    }

    public func showSettings() {
        if settingsWindowController == nil {
            let initialTab: SettingsTab = accessibilityGrantedAtLaunch ? .general : .permissions
            settingsWindowController = SettingsWindowController(
                settings: settings,
                initialTab: initialTab
            )
        }
        settingsWindowController?.show()
        didOpenSettingsOnFirstLaunch = true
    }

    @objc public func openSettings(_ sender: Any?) {
        showSettings()
    }

    // MARK: - Outcome handling

    private func handle(_ outcome: SnapOutcome) {
        switch outcome {
        case .success:
            if settings.playSounds {
                NSSound(named: .pop)?.play()
            }
        case .accessibilityRequired:
            presentError("SnapGrid needs Accessibility permission to move windows. Open Settings → Permissions to grant it.")
        case .noActiveWindow:
            presentError("SnapGrid couldn't find an active window to snap.")
        case .noScreen:
            presentError("SnapGrid couldn't detect a display to snap to.")
        case .error(let message):
            presentError(message)
        }
    }

    private func presentError(_ message: String) {
        guard settings.debugLogging else {
            // Stay quiet in normal use; surface in the menu only when debug is on.
            print("[SnapGrid] \(message)")
            return
        }
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "SnapGrid"
            alert.informativeText = message
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}
