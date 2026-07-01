import Foundation

/// A pair of actions sharing the same key + modifier combination.
public struct ShortcutConflict: Equatable, Hashable {
    public let keyCode: UInt32
    public let modifiers: UInt32
    public let actions: [SnapAction]

    public init(keyCode: UInt32, modifiers: UInt32, actions: [SnapAction]) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.actions = actions
    }
}

/// Detects hotkey collisions so the Shortcuts UI can warn the user before saving.
public enum ShortcutConflictDetector {
    /// Returns one `ShortcutConflict` per duplicated (key, modifiers) pair,
    /// listing every action that uses it.
    public static func conflicts(in hotkeys: [SnapAction: Hotkey]) -> [ShortcutConflict] {
        var groups: [HotkeySignature: [SnapAction]] = [:]

        for (action, hotkey) in hotkeys where hotkey.isEnabled && hotkey.modifiers != 0 {
            let signature = HotkeySignature(keyCode: hotkey.keyCode, modifiers: hotkey.modifiers)
            groups[signature, default: []].append(action)
        }

        return groups
            .filter { $0.value.count > 1 }
            .map { signature, actions in
                ShortcutConflict(keyCode: signature.keyCode, modifiers: signature.modifiers, actions: actions.sorted { $0.rawValue < $1.rawValue })
            }
    }

    /// Returns the set of actions (other than `action`) that already use `hotkey`.
    public static func conflicts(
        for hotkey: Hotkey,
        excluding action: SnapAction,
        in hotkeys: [SnapAction: Hotkey]
    ) -> [SnapAction] {
        guard hotkey.isEnabled, hotkey.modifiers != 0 else { return [] }
        return hotkeys
            .filter { otherAction, otherHotkey in
                otherAction != action
                    && otherHotkey.isEnabled
                    && otherHotkey.keyCode == hotkey.keyCode
                    && otherHotkey.modifiers == hotkey.modifiers
            }
            .map(\.key)
            .sorted { $0.rawValue < $1.rawValue }
    }

    /// `true` when assigning `hotkey` to `action` would collide with another action.
    public static func hasConflict(
        for hotkey: Hotkey,
        excluding action: SnapAction,
        in hotkeys: [SnapAction: Hotkey]
    ) -> Bool {
        !conflicts(for: hotkey, excluding: action, in: hotkeys).isEmpty
    }
}

private struct HotkeySignature: Hashable {
    let keyCode: UInt32
    let modifiers: UInt32
}
