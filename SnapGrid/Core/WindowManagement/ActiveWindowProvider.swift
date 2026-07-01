import AppKit
import ApplicationServices

/// A snapshot of the window that currently has keyboard focus.
public struct ActiveWindow {
    /// The AXUIElement representing the window. Used to set position/size.
    public let element: AXUIElement
    /// The window frame in flipped screen coordinates (matches NSSScreen).
    public let frame: CGRect
    /// A stable identifier built from the owning PID and the AX window number.
    public let identifier: String
    /// Human readable application / window title for diagnostics.
    public let title: String
}

/// Locates the frontmost window through the Accessibility API.
public final class ActiveWindowProvider {
    public init() {}

    /// Returns the currently focused window, or `nil` if it cannot be resolved.
    public func activeWindow() -> ActiveWindow? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        return activeWindow(in: app)
    }

    /// Returns the focused window for a specific running application.
    public func activeWindow(in app: NSRunningApplication) -> ActiveWindow? {
        let axApp = AXUIElementCreateApplication(app.processIdentifier)

        var focusedWindowRef: CFTypeRef?
        let windowResult = AXUIElementCopyAttributeValue(
            axApp,
            kAXFocusedWindowAttribute as CFString,
            &focusedWindowRef
        )

        guard windowResult == .success,
              let window = focusedWindowRef
        else {
            return fallbackWindow(from: axApp, pid: app.processIdentifier)
        }

        let windowElement = window as! AXUIElement
        return makeActiveWindow(from: windowElement, pid: app.processIdentifier)
    }

    // MARK: - Private

    private func makeActiveWindow(from window: AXUIElement, pid: pid_t) -> ActiveWindow? {
        guard let position = CGPoint(axValue: readValue(window, attribute: kAXPositionAttribute)),
              let size = CGSize(axValue: readValue(window, attribute: kAXSizeAttribute))
        else {
            return nil
        }

        let windowNumber = windowIdentifier(from: window, pid: pid)
        let title = readString(window, attribute: kAXTitleAttribute) ?? "Window"

        return ActiveWindow(
            element: window,
            frame: CGRect(origin: position, size: size),
            identifier: windowNumber,
            title: title
        )
    }

    private func readValue(_ element: AXUIElement, attribute: String) -> CFTypeRef? {
        var value: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
        return result == .success ? value : nil
    }

    private func readString(_ element: AXUIElement, attribute: String) -> String? {
        guard let value = readValue(element, attribute: attribute) else { return nil }
        return value as? String
    }

    private func windowIdentifier(from window: AXUIElement, pid: pid_t) -> String {
        var windowID = CGWindowID(0)
        let count = _AXUIElementGetWindow(window, &windowID)
        if count == .success, windowID != 0 {
            return "\(pid):\(windowID)"
        }
        // Fall back to the window's persistent AX identifier when available.
        if let axID = readValue(window, attribute: kAXIdentifierAttribute) as? String, !axID.isEmpty {
            return "\(pid):ax:\(axID)"
        }
        return "\(pid):unknown"
    }

    /// Tries the first window of the application when there is no focused window
    /// (some apps do not expose `kAXFocusedWindowAttribute`).
    private func fallbackWindow(from axApp: AXUIElement, pid: pid_t) -> ActiveWindow? {
        var windowsRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            axApp,
            kAXWindowsAttribute as CFString,
            &windowsRef
        )
        guard result == .success,
              let windows = windowsRef as? [AXUIElement],
              let first = windows.first
        else {
            return nil
        }
        return makeActiveWindow(from: first, pid: pid)
    }
}

// MARK: - AXValue helpers

private func _AXUIElementGetWindow(_ element: AXUIElement, _ windowID: inout CGWindowID) -> AXError {
    // `_AXUIElementGetWindow` is a private but long-standing API used by every
    // macOS window manager to obtain a stable CGWindowID for an AX window.
    let function = unsafeBitCast(
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), "_AXUIElementGetWindow"),
        to: (@convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> AXError).self
    )
    return function(element, &windowID)
}

private extension CGPoint {
    init?(axValue value: CFTypeRef?) {
        guard let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        let axValue = value as! AXValue
        var point = CGPoint.zero
        guard AXValueGetValue(axValue, .cgPoint, &point) else { return nil }
        self = point
    }
}

private extension CGSize {
    init?(axValue value: CFTypeRef?) {
        guard let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        let axValue = value as! AXValue
        var size = CGSize.zero
        guard AXValueGetValue(axValue, .cgSize, &size) else { return nil }
        self = size
    }
}
