import AppKit
import SwiftUI
import Combine

/// Owns the Settings `NSWindow` and hosts the SwiftUI settings root view inside
/// it. Applies the chosen appearance (System / Light / Dark) to the window.
public final class SettingsWindowController: NSWindowController {
    private let settings: SettingsStore
    private var cancellables = Set<AnyCancellable>()

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public init(settings: SettingsStore, initialTab: SettingsTab = .general) {
        self.settings = settings

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 760, height: 560),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "SnapGrid Settings"
        window.titlebarAppearsTransparent = false
        window.titleVisibility = .visible
        window.isReleasedWhenClosed = false
        window.isOpaque = false
        window.backgroundColor = NSColor.windowBackgroundColor
        window.center()
        window.minSize = NSSize(width: 720, height: 540)

        super.init(window: window)

        let root = SettingsRootView(initialTab: initialTab).environmentObject(settings)
        window.contentViewController = NSHostingController(rootView: root)

        applyAppearance(settings.appearance)
        settings.$appearance
            .receive(on: RunLoop.main)
            .sink { [weak self] mode in
                self?.applyAppearance(mode)
            }
            .store(in: &cancellables)
    }

    /// Brings the Settings window to the front.
    public func show() {
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func applyAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .dark:
            window?.appearance = NSAppearance(named: .darkAqua)
        case .light:
            window?.appearance = NSAppearance(named: .aqua)
        case .system:
            window?.appearance = nil
        }
    }
}
