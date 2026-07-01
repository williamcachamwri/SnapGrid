import AppKit
import CoreGraphics

/// Best-effort detection of the Screen Recording permission. The app does not
/// require it for window snapping today, but the Settings UI surfaces its status
/// so it is ready for a future preview overlay.
public final class ScreenRecordingPermissionService {
    public static let shared = ScreenRecordingPermissionService()

    public init() {}

    public enum Status {
        case granted
        case denied
        case unknown
    }

    /// `true` when capture access has already been granted. There is no public
    /// synchronous API for this on every OS version, so we preflight.
    public var isGranted: Bool {
        CGPreflightScreenCaptureAccess()
    }

    /// Best-effort status guess. Falls back to `.unknown` when undeterminable.
    public var status: Status {
        if CGPreflightScreenCaptureAccess() {
            return .granted
        }
        return .unknown
    }

    /// Triggers the system prompt for Screen Recording permission.
    @discardableResult
    public func request() -> Bool {
        CGRequestScreenCaptureAccess()
    }

    /// Opens the Screen Recording section of System Settings.
    public func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }
}
