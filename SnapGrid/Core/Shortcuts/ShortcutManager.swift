import AppKit
import Carbon.HIToolbox

/// Registers global keyboard shortcuts with the Carbon Event HotKey API and
/// forwards them to `actionHandler`. Carbon is used (rather than a third party
/// package) to keep the dependency footprint minimal and fully self-contained.
public final class ShortcutManager {
    public static let shared = ShortcutManager()

    /// Invoked on the main thread with the action whose hotkey was pressed.
    public var actionHandler: ((SnapAction) -> Void)?

    private var idToAction: [UInt32: SnapAction] = [:]
    private var registeredRefs: [EventHotKeyRef] = []
    private var eventHandler: EventHandlerRef?
    private var nextID: UInt32 = 0xA000
    private var isInstalled = false

    public init() {}

    deinit {
        unregisterAll()
        if let eventHandler {
            RemoveEventHandler(eventHandler)
        }
    }

    /// Replaces every active hotkey with `hotkeys`. Only enabled entries with at
    /// least one modifier are registered.
    public func register(hotkeys: [SnapAction: Hotkey]) {
        unregisterAll()
        installEventHandlerIfNeeded()

        for (action, hotkey) in hotkeys where hotkey.isEnabled && hotkey.modifiers != 0 {
            registerOne(action: action, hotkey: hotkey)
        }
    }

    /// Removes every registered hotkey.
    public func unregisterAll() {
        for ref in registeredRefs {
            UnregisterEventHotKey(ref)
        }
        registeredRefs.removeAll()
        idToAction.removeAll()
    }

    /// Looks up the action associated with a Carbon hotkey identifier.
    public func action(forID id: UInt32) -> SnapAction? {
        idToAction[id]
    }

    // MARK: - Private

    private func installEventHandlerIfNeeded() {
        guard !isInstalled else { return }
        isInstalled = true
        SharedHotKeyManager = self

        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        var handler: EventHandlerRef?
        let status = InstallEventHandler(
            GetEventDispatcherTarget(),
            hotKeyEventHandlerCallback,
            1,
            &spec,
            nil,
            &handler
        )
        if status == noErr {
            eventHandler = handler
        }
    }

    private func registerOne(action: SnapAction, hotkey: Hotkey) {
        nextID &+= 1
        let id = nextID
        let hotKeyID = EventHotKeyID(signature: fourCharCode("sgrp"), id: id)

        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(
            hotkey.keyCode,
            hotkey.modifiers,
            hotKeyID,
            GetEventDispatcherTarget(),
            0,
            &ref
        )

        guard status == noErr, let ref else {
            #if DEBUG
            print("[SnapGrid] Failed to register hotkey for \(action.rawValue): \(status)")
            #endif
            return
        }

        registeredRefs.append(ref)
        idToAction[id] = action
    }
}

/// Strong reference used by the C callback (Carbon callbacks cannot capture
/// context). Set while the manager installs its handler.
private(set) var SharedHotKeyManager: ShortcutManager?

private func fourCharCode(_ string: String) -> OSType {
    var result: UInt32 = 0
    for scalar in string.prefix(4).unicodeScalars {
        result = (result << 8) | (scalar.value & 0xFF)
    }
    return result
}

private let hotKeyEventHandlerCallback: @convention(c) (EventHandlerCallRef?, EventRef?, UnsafeMutableRawPointer?) -> OSStatus = { _, event, _ in
    guard let event else { return OSStatus(eventNotHandledErr) }

    var hotKeyID = EventHotKeyID()
    var actualSize = UInt32(0)
    let status = GetEventParameter(
        event,
        EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID),
        nil,
        UInt32(MemoryLayout<EventHotKeyID>.size),
        &actualSize,
        &hotKeyID
    )
    guard status == noErr else { return status }

    guard let manager = SharedHotKeyManager, let action = manager.action(forID: hotKeyID.id) else {
        return eventNotHandledErr
    }

    DispatchQueue.main.async {
        manager.actionHandler?(action)
    }
    return noErr
}
