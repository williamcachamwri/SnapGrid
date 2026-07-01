import AppKit
import ServiceManagement

/// Manages "Launch at Login" through the modern `SMAppService` API (macOS 13+).
public enum LaunchAtLoginController {
    public static var isEnabled: Bool {
        switch SMAppService.mainApp.status {
        case .enabled:
            return true
        default:
            return false
        }
    }

    public static func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            #if DEBUG
            print("[SnapGrid] Launch at login failed: \(error.localizedDescription)")
            #endif
        }
    }

    public static var statusDescription: String {
        switch SMAppService.mainApp.status {
        case .enabled:
            return "Enabled"
        case .notRegistered:
            return "Not registered"
        case .requiresApproval:
            return "Requires approval"
        case .notFound:
            return "Login item not found"
        @unknown default:
            return "Unknown"
        }
    }
}
