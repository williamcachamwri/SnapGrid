import Foundation

/// Every action the user can trigger through a global hotkey or the menu.
///
/// `restore` is special: it is not a screen layout and is handled directly by
/// `WindowManager` instead of `SnapLayout`.
public enum SnapAction: String, CaseIterable, Codable, Identifiable, Hashable {
    case leftHalf
    case rightHalf
    case topHalf
    case bottomHalf
    case maximize
    case center
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
    case restore

    public var id: String { rawValue }

    /// `true` for actions that map to a deterministic screen region.
    public var isLayout: Bool {
        switch self {
        case .restore:
            return false
        default:
            return true
        }
    }

    /// Human readable name shown in the Layouts and Shortcuts tabs.
    public var displayName: String {
        switch self {
        case .leftHalf:
            return "Left Half"
        case .rightHalf:
            return "Right Half"
        case .topHalf:
            return "Top Half"
        case .bottomHalf:
            return "Bottom Half"
        case .maximize:
            return "Maximize"
        case .center:
            return "Center"
        case .topLeft:
            return "Top Left"
        case .topRight:
            return "Top Right"
        case .bottomLeft:
            return "Bottom Left"
        case .bottomRight:
            return "Bottom Right"
        case .restore:
            return "Restore / Center"
        }
    }

    /// A short subtitle describing the action.
    public var subtitle: String {
        switch self {
        case .leftHalf, .rightHalf, .topHalf, .bottomHalf:
            return "Half of the active screen"
        case .maximize:
            return "Fill the whole screen"
        case .center:
            return "Center without resizing"
        case .topLeft, .topRight, .bottomLeft, .bottomRight:
            return "Quarter of the active screen"
        case .restore:
            return "Undo the last snap or center"
        }
    }
}
