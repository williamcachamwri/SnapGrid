import Foundation
import CoreGraphics

/// A rectangle in screen space using the same flipped coordinate system as
/// `NSScreen` (origin in the bottom-left corner). Kept as a value type so the
/// layout math is fully unit-testable without AppKit.
public struct ScreenRect: Equatable, Hashable, Codable {
    public var origin: CGPoint
    public var size: CGSize

    public init(origin: CGPoint = .zero, size: CGSize = .zero) {
        self.origin = origin
        self.size = size
    }

    public init(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) {
        self.origin = CGPoint(x: x, y: y)
        self.size = CGSize(width: width, height: height)
    }

    public var minX: CGFloat { origin.x }
    public var minY: CGFloat { origin.y }
    public var midX: CGFloat { origin.x + size.width / 2 }
    public var midY: CGFloat { origin.y + size.height / 2 }
    public var maxX: CGFloat { origin.x + size.width }
    public var maxY: CGFloat { origin.y + size.height }
    public var width: CGFloat { size.width }
    public var height: CGFloat { size.height }

    /// Returns `self` shrunk by `inset` points on every side.
    public func insetBy(_ inset: CGFloat) -> ScreenRect {
        guard inset > 0 else { return self }
        let doubled = inset * 2
        guard size.width > doubled, size.height > doubled else {
            return ScreenRect(midX, midY, max(size.width, 0), max(size.height, 0))
        }
        return ScreenRect(
            origin.x + inset,
            origin.y + inset,
            size.width - doubled,
            size.height - doubled
        )
    }

    public var cgRect: CGRect {
        CGRect(x: origin.x, y: origin.y, width: size.width, height: size.height)
    }

    public static let zero = ScreenRect(origin: .zero, size: .zero)
}

/// Pure, side-effect free functions that translate a `SnapAction` into a target
/// frame inside a given visible screen rectangle. All coordinate math lives here
/// so it can be exercised by `SnapLayoutTests`.
public enum SnapLayout {
    /// The fraction of the visible frame used when centering a window.
    public static let centerFraction: CGFloat = 0.75

    /// Returns the target frame for `action` inside `visibleFrame`, applying
    /// `gap` points of padding around the resulting region.
    ///
    /// `gap` is applied as a margin on every side of the computed region, so two
    /// snapped halves end up separated by `2 * gap` points and windows keep
    /// `gap` points away from the screen edge (menu bar / dock are already
    /// excluded by `NSScreen.visibleFrame`).
    public static func frame(
        for action: SnapAction,
        in visibleFrame: ScreenRect,
        gap: CGFloat = 0
    ) -> ScreenRect {
        region(for: action, in: visibleFrame).insetBy(gap)
    }

    /// The raw region for `action` before gap insets are applied.
    public static func region(for action: SnapAction, in frame: ScreenRect) -> ScreenRect {
        let left = frame.minX
        let bottom = frame.minY
        let midX = frame.midX
        let midY = frame.midY
        let halfWidth = frame.width / 2
        let halfHeight = frame.height / 2
        let fullWidth = frame.width
        let fullHeight = frame.height

        switch action {
        case .maximize:
            return frame
        case .leftHalf:
            return ScreenRect(left, bottom, halfWidth, fullHeight)
        case .rightHalf:
            return ScreenRect(midX, bottom, halfWidth, fullHeight)
        case .topHalf:
            return ScreenRect(left, midY, fullWidth, halfHeight)
        case .bottomHalf:
            return ScreenRect(left, bottom, fullWidth, halfHeight)
        case .topLeft:
            return ScreenRect(left, midY, halfWidth, halfHeight)
        case .topRight:
            return ScreenRect(midX, midY, halfWidth, halfHeight)
        case .bottomLeft:
            return ScreenRect(left, bottom, halfWidth, halfHeight)
        case .bottomRight:
            return ScreenRect(midX, bottom, halfWidth, halfHeight)
        case .center:
            return centeredFrame(in: frame)
        case .restore:
            // Restore is resolved by WindowManager against stored history.
            // Falling back to a centered region keeps the function total.
            return centeredFrame(in: frame)
        }
    }

    /// Centers a window inside `frame`, sizing it to `centerFraction` of the
    /// available space while keeping it on a whole-pixel grid.
    public static func centeredFrame(in frame: ScreenRect) -> ScreenRect {
        let targetWidth = (frame.width * centerFraction).rounded()
        let targetHeight = (frame.height * centerFraction).rounded()
        let x = frame.minX + ((frame.width - targetWidth) / 2).rounded()
        let y = frame.minY + ((frame.height - targetHeight) / 2).rounded()
        return ScreenRect(x, y, targetWidth, targetHeight)
    }
}
