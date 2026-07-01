import AppKit
import ApplicationServices

/// Human readable outcome of a snap operation, surfaced back to the UI/menu.
public enum SnapOutcome: Equatable {
    case success
    case accessibilityRequired
    case noActiveWindow
    case noScreen
    case error(String)
}

/// Orchestrates the whole snap flow: find the active window, resolve its screen,
/// compute the target frame, persist the previous frame for restore, and apply
/// the new frame through the Accessibility API.
public final class WindowManager {
    public static let shared = WindowManager()

    private let windowProvider: ActiveWindowProvider
    private let frameStore: WindowFrameStore
    /// Called whenever a snap produces an error so the app can surface it.
    public var outcomeHandler: ((SnapOutcome) -> Void)?

    public init(
        windowProvider: ActiveWindowProvider = ActiveWindowProvider(),
        frameStore: WindowFrameStore = .shared
    ) {
        self.windowProvider = windowProvider
        self.frameStore = frameStore
    }

    // MARK: - Public

    /// Performs `action` against the currently focused window.
    @discardableResult
    public func perform(_ action: SnapAction, preferences: SnappingPreferences) -> SnapOutcome {
        guard AXIsProcessTrusted() else {
            return report(.accessibilityRequired)
        }

        guard let window = windowProvider.activeWindow() else {
            return report(.noActiveWindow)
        }

        if preferences.ignoreMinimized, isMinimized(window.element) {
            return report(.noActiveWindow)
        }

        let visibleScreens = Self.visibleScreenFrames()
        guard !visibleScreens.isEmpty else {
            return report(.noScreen)
        }

        let windowRect = ScreenRect(
            window.frame.origin.x,
            window.frame.origin.y,
            window.frame.width,
            window.frame.height
        )

        guard let targetScreen = ScreenResolver.screenByCenter(forWindow: windowRect, in: visibleScreens)
            ?? ScreenResolver.screen(forWindow: windowRect, in: visibleScreens)
        else {
            return report(.noScreen)
        }

        if action == .restore {
            return performRestore(window: window, windowRect: windowRect, screen: targetScreen, preferences: preferences)
        }

        let targetFrame = SnapLayout.frame(for: action, in: targetScreen, gap: preferences.snapGap)

        if preferences.restorePreviousFrame {
            frameStore.store(windowRect, for: window.identifier)
        }

        applyFrame(targetFrame, to: window.element, animate: preferences.snapAnimation)
        return report(.success)
    }

    /// Centers the active window without resizing it.
    @discardableResult
    public func centerActive(preferences: SnappingPreferences) -> SnapOutcome {
        perform(.center, preferences: preferences)
    }

    // MARK: - Restore

    private func performRestore(
        window: ActiveWindow,
        windowRect: ScreenRect,
        screen: ScreenRect,
        preferences: SnappingPreferences
    ) -> SnapOutcome {
        if let stored = frameStore.frame(for: window.identifier) {
            frameStore.clear(for: window.identifier)
            applyFrame(stored, to: window.element, animate: preferences.snapAnimation)
            return report(.success)
        }

        // Nothing to restore: center the window in its current size.
        let current = windowRect
        let x = screen.midX - current.width / 2
        let y = screen.midY - current.height / 2
        let centered = ScreenRect(x, y, current.width, current.height)
        applyFrame(centered, to: window.element, animate: preferences.snapAnimation)
        return report(.success)
    }

    // MARK: - Applying frames

    private func applyFrame(_ frame: ScreenRect, to window: AXUIElement, animate: Bool) {
        if animate {
            animateFrame(to: frame, on: window)
        } else {
            setFrame(frame, on: window)
        }
    }

    private func setFrame(_ frame: ScreenRect, on window: AXUIElement) {
        var origin = frame.cgRect.origin
        var size = frame.cgRect.size

        if let originValue = AXValueCreate(.cgPoint, &origin) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, originValue)
        }
        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
        }
    }

    /// Lightweight stepped animation. The Accessibility API does not animate
    /// natively, so we interpolate a handful of frames on the main thread.
    private func animateFrame(to target: ScreenRect, on window: AXUIElement) {
        guard let current = currentFrame(of: window) else {
            setFrame(target, on: window)
            return
        }

        let steps = 8
        for index in 1...steps {
            let progress = CGFloat(index) / CGFloat(steps)
            let interpolated = ScreenRect(
                lerp(current.minX, target.minX, progress),
                lerp(current.minY, target.minY, progress),
                lerp(current.width, target.width, progress),
                lerp(current.height, target.height, progress)
            )
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.012) { [weak self] in
                self?.setFrame(interpolated, on: window)
            }
        }
    }

    private func currentFrame(of window: AXUIElement) -> ScreenRect? {
        var positionRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionRef) == .success,
              AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let positionValue = positionRef, let sizeValue = sizeRef,
              CFGetTypeID(positionValue) == AXValueGetTypeID(),
              CFGetTypeID(sizeValue) == AXValueGetTypeID()
        else {
            return nil
        }

        var point = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(positionValue as! AXValue, .cgPoint, &point)
        AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)
        return ScreenRect(point.x, point.y, size.width, size.height)
    }

    // MARK: - Helpers

    private func isMinimized(_ window: AXUIElement) -> Bool {
        var minimizedRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXMinimizedAttribute as CFString, &minimizedRef) == .success,
              let value = minimizedRef as? Bool
        else {
            return false
        }
        return value
    }

    private func lerp(_ a: CGFloat, _ b: CGFloat, _ progress: CGFloat) -> CGFloat {
        a + (b - a) * progress
    }

    @discardableResult
    private func report(_ outcome: SnapOutcome) -> SnapOutcome {
        outcomeHandler?(outcome)
        return outcome
    }

    /// Collects the visible frames of every attached display, converted to the
    /// flipped `ScreenRect` coordinate space.
    public static func visibleScreenFrames() -> [ScreenRect] {
        NSScreen.screens.map { screen in
            let frame = screen.visibleFrame
            return ScreenRect(frame.origin.x, frame.origin.y, frame.width, frame.height)
        }
    }
}

/// Snapping preferences forwarded from `SettingsStore` so the window manager
/// stays decoupled from UserDefaults.
public struct SnappingPreferences {
    public var snapGap: CGFloat
    public var snapAnimation: Bool
    public var ignoreMinimized: Bool
    public var restorePreviousFrame: Bool

    public init(
        snapGap: CGFloat = 0,
        snapAnimation: Bool = false,
        ignoreMinimized: Bool = false,
        restorePreviousFrame: Bool = true
    ) {
        self.snapGap = snapGap
        self.snapAnimation = snapAnimation
        self.ignoreMinimized = ignoreMinimized
        self.restorePreviousFrame = restorePreviousFrame
    }
}
