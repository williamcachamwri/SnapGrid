import AppKit
import ApplicationServices

/// Observes and requests the Accessibility permission required to move windows.
public final class AccessibilityPermissionService {
    public static let shared = AccessibilityPermissionService()

    public init() {}

    /// `true` when the app is trusted and may use the Accessibility API.
    public var isGranted: Bool {
        AXIsProcessTrusted()
    }

    /// Prompts the user once for the permission (shows the system dialog and
    /// opens the Privacy & Security pane).
    public func request() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): kCFBooleanTrue] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    /// Opens the Accessibility section of System Settings.
    public func openSystemSettings() {
        openSettingsURL(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    private func openSettingsURL(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}
