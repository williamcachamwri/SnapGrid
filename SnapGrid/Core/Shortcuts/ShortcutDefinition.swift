import AppKit
import Carbon.HIToolbox

/// A recorded global hotkey. `modifiers` uses the same Carbon bit constants
/// (`cmdKey`, `optionKey`, `controlKey`, `shiftKey`) that
/// `RegisterEventHotKey` expects, so recording and registration share one
/// representation.
public struct Hotkey: Codable, Equatable, Hashable {
    public var keyCode: UInt32
    public var modifiers: UInt32
    public var isEnabled: Bool

    public init(keyCode: UInt32, modifiers: UInt32, isEnabled: Bool = true) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.isEnabled = isEnabled
    }

    // MARK: - Well known key codes

    public static let leftArrow: UInt32 = 123
    public static let rightArrow: UInt32 = 124
    public static let downArrow: UInt32 = 125
    public static let upArrow: UInt32 = 126

    // MARK: - Convenience constructors

    public static func arrows(
        _ keyCode: UInt32,
        control: Bool = false,
        option: Bool = false,
        command: Bool = false,
        shift: Bool = false
    ) -> Hotkey {
        Hotkey(keyCode: keyCode, modifiers: Self.modifierBits(control: control, option: option, command: command, shift: shift))
    }

    public static func modifierBits(control: Bool, option: Bool, command: Bool, shift: Bool) -> UInt32 {
        var bits: UInt32 = 0
        if control { bits |= UInt32(controlKey) }
        if option { bits |= UInt32(optionKey) }
        if command { bits |= UInt32(cmdKey) }
        if shift { bits |= UInt32(shiftKey) }
        return bits
    }

    public var hasControl: Bool { modifiers & UInt32(controlKey) != 0 }
    public var hasOption: Bool { modifiers & UInt32(optionKey) != 0 }
    public var hasCommand: Bool { modifiers & UInt32(cmdKey) != 0 }
    public var hasShift: Bool { modifiers & UInt32(shiftKey) != 0 }

    /// Builds from a key-down `NSEvent` captured by the recorder. Requires at
    /// least one modifier so plain typing is never captured as a global hotkey.
    public init?(event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard !flags.isEmpty else { return nil }
        modifiers = Self.modifierBits(
            control: flags.contains(.control),
            option: flags.contains(.option),
            command: flags.contains(.command),
            shift: flags.contains(.shift)
        )
        keyCode = UInt32(event.keyCode)
        isEnabled = true
    }

    /// Human readable representation, e.g. `⌃⌥←`.
    public var displayString: String {
        guard isEnabled else { return "Disabled" }
        var parts: [String] = []
        if hasControl { parts.append("⌃") }
        if hasOption { parts.append("⌥") }
        if hasCommand { parts.append("⌘") }
        if hasShift { parts.append("⇧") }
        parts.append(Self.keyName(for: keyCode))
        return parts.joined()
    }

    /// Maps a Carbon virtual key code to a readable glyph/name.
    public static func keyName(for keyCode: UInt32) -> String {
        switch keyCode {
        case Self.leftArrow: return "←"
        case Self.rightArrow: return "→"
        case Self.upArrow: return "↑"
        case Self.downArrow: return "↓"
        case 36: return "Return"
        case 48: return "Tab"
        case 49: return "Space"
        case 51: return "⌫"
        case 53: return "Esc"
        case 122: return "F1"
        case 120: return "F2"
        case 99: return "F3"
        case 118: return "F4"
        case 96: return "F5"
        case 97: return "F6"
        case 98: return "F7"
        case 100: return "F8"
        case 101: return "F9"
        default:
            if let character = Self.translate(keyCode: keyCode) {
                return character
            }
            return "Key \(keyCode)"
        }
    }

    /// Best-effort translation of a virtual key code into its character using
    /// the current keyboard layout.
    public static func translate(keyCode: UInt32) -> String? {
        guard let data = currentKeyboardLayoutData() else { return nil }
        return data.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) -> String? in
            guard let base = buffer.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }
            var deadKeyState: UInt32 = 0
            var chars = [UniChar](repeating: 0, count: 4)
            var length = 0
            let status = UCKeyTranslate(
                base,
                UInt16(keyCode),
                UInt16(kUCKeyActionDisplay),
                0,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit),
                &deadKeyState,
                4,
                &length,
                &chars
            )
            guard status == noErr, length > 0 else { return nil }
            return String(utf16CodeUnits: chars, count: length)
        }
    }

    private static func currentKeyboardLayoutData() -> CFData? {
        let source = TISGetCurrentKeyboardLayout()
        guard let pointer = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        return unsafeBitCast(pointer, to: CFData.self)
    }
}

/// The default hotkey assigned to every shortcut action. Users can override any
/// of these from the Shortcuts tab; actions not present here have no default and
/// must be recorded before they become active.
public enum ShortcutDefinition {
    /// The default set required by the product spec.
    public static let defaultShortcuts: [SnapAction: Hotkey] = [
        .leftHalf: Hotkey.arrows(Hotkey.leftArrow, control: true, option: true),
        .rightHalf: Hotkey.arrows(Hotkey.rightArrow, control: true, option: true),
        .maximize: Hotkey.arrows(Hotkey.upArrow, control: true, option: true),
        .restore: Hotkey.arrows(Hotkey.downArrow, control: true, option: true),
        .topLeft: Hotkey.arrows(Hotkey.leftArrow, control: true, option: true, command: true),
        .topRight: Hotkey.arrows(Hotkey.rightArrow, control: true, option: true, command: true),
        .bottomLeft: Hotkey.arrows(Hotkey.leftArrow, control: true, option: true, shift: true),
        .bottomRight: Hotkey.arrows(Hotkey.rightArrow, control: true, option: true, shift: true),
    ]

    /// Returns the default hotkey for `action`, or `nil` when none is defined.
    public static func defaultHotkey(for action: SnapAction) -> Hotkey {
        defaultShortcuts[action] ?? Hotkey(keyCode: 0, modifiers: 0, isEnabled: false)
    }

    /// `true` when `action` ships with a default hotkey.
    public static func hasDefault(_ action: SnapAction) -> Bool {
        defaultShortcuts[action] != nil
    }
}
