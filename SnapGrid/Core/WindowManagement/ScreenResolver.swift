import Foundation

/// Resolves which display a window currently belongs to. Implemented against the
/// value-type `ScreenRect` so it is unit-testable without a real multi-monitor
/// setup.
public enum ScreenResolver {
    /// Returns the screen whose visible frame overlaps the most area with the
    /// given window. Ties are broken by the first screen in `screens`.
    public static func screen(forWindow window: ScreenRect, in screens: [ScreenRect]) -> ScreenRect? {
        guard !screens.isEmpty else { return nil }
        var bestScreen = screens[0]
        var bestArea = intersectionArea(window, bestScreen)

        for screen in screens.dropFirst() {
            let area = intersectionArea(window, screen)
            if area > bestArea {
                bestArea = area
                bestScreen = screen
            }
        }

        return bestScreen
    }

    /// Returns the overlap area shared by two rectangles. Zero when they do not
    /// intersect.
    public static func intersectionArea(_ a: ScreenRect, _ b: ScreenRect) -> CGFloat {
        let overlapX = max(0, min(a.maxX, b.maxX) - max(a.minX, b.minX))
        let overlapY = max(0, min(a.maxY, b.maxY) - max(a.minY, b.minY))
        return overlapX * overlapY
    }

    /// Convenience: returns the center point of `window`.
    public static func center(of window: ScreenRect) -> CGPoint {
        CGPoint(x: window.midX, y: window.midY)
    }

    /// Returns the screen that contains the center point of `window`, falling
    /// back to the highest-overlap screen when the center is off-screen.
    public static func screenByCenter(forWindow window: ScreenRect, in screens: [ScreenRect]) -> ScreenRect? {
        guard !screens.isEmpty else { return nil }
        let center = self.center(of: window)
        for screen in screens {
            if center.x >= screen.minX, center.x < screen.maxX,
               center.y >= screen.minY, center.y < screen.maxY
            {
                return screen
            }
        }
        return screen(forWindow: window, in: screens)
    }
}
