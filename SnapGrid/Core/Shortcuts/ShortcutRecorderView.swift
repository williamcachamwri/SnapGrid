import AppKit
import SwiftUI

/// A SwiftUI-bridged capture field that records a global hotkey. When
/// `isRecording` flips to `true` it becomes the first responder and waits for
/// the next key press with modifiers. Esc cancels, Backspace clears.
public struct ShortcutRecorderView: NSViewRepresentable {
    public let isRecording: Bool
    public let placeholder: String
    public let onRecord: (Hotkey) -> Void
    public let onCancel: () -> Void
    public let onClear: () -> Void
    public let onTap: () -> Void

    public init(
        isRecording: Bool,
        placeholder: String = "Click to record",
        onRecord: @escaping (Hotkey) -> Void,
        onCancel: @escaping () -> Void,
        onClear: @escaping () -> Void,
        onTap: @escaping () -> Void = {}
    ) {
        self.isRecording = isRecording
        self.placeholder = placeholder
        self.onRecord = onRecord
        self.onCancel = onCancel
        self.onClear = onClear
        self.onTap = onTap
    }

    public func makeNSView(context: Context) -> RecorderCaptureView {
        let view = RecorderCaptureView()
        view.coordinator = context.coordinator
        view.placeholderString = placeholder
        return view
    }

    public func updateNSView(_ nsView: RecorderCaptureView, context: Context) {
        context.coordinator.onRecord = onRecord
        context.coordinator.onCancel = onCancel
        context.coordinator.onClear = onClear
        context.coordinator.onTap = onTap
        nsView.placeholderString = placeholder
        nsView.setRecording(isRecording)
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(onRecord: onRecord, onCancel: onCancel, onClear: onClear)
    }

    public final class Coordinator {
        public var onRecord: (Hotkey) -> Void
        public var onCancel: () -> Void
        public var onClear: () -> Void
        public var onTap: (() -> Void)?

        init(
            onRecord: @escaping (Hotkey) -> Void,
            onCancel: @escaping () -> Void,
            onClear: @escaping () -> Void
        ) {
            self.onRecord = onRecord
            self.onCancel = onCancel
            self.onClear = onClear
        }
    }
}

/// The backing AppKit control that actually receives key events.
public final class RecorderCaptureView: NSView {
    public var coordinator: ShortcutRecorderView.Coordinator?
    public var placeholderString: String = "Click to record"
    public var isRecording = false {
        didSet { needsDisplay = true }
    }

    public override var acceptsFirstResponder: Bool { true }
    public override var canBecomeKeyView: Bool { true }
    public override var isFlipped: Bool { true }

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func setRecording(_ recording: Bool) {
        isRecording = recording
        if recording {
            window?.makeFirstResponder(self)
        }
    }

    public override func mouseDown(with event: NSEvent) {
        // Tapping the field while not recording hands control back to SwiftUI
        // (handled via the `onTap` closure) so it can enter recording mode.
        super.mouseDown(with: event)
        coordinator?.onTap?()
    }

    public override func draw(_ dirtyRect: NSRect) {
        let background = isRecording
            ? NSColor.controlAccentColor.withAlphaComponent(0.18)
            : NSColor.controlBackgroundColor
        background.setFill()
        NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 6, yRadius: 6).fill()

        let text = isRecording ? "Recording…" : placeholderString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12, weight: .medium),
            .foregroundColor: isRecording ? NSColor.controlAccentColor : NSColor.secondaryLabelColor,
        ]
        let size = (text as NSString).size(withAttributes: attributes)
        let origin = NSPoint(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2
        )
        (text as NSString).draw(at: origin, withAttributes: attributes)
    }

    public override func keyDown(with event: NSEvent) {
        guard isRecording else {
            super.keyDown(with: event)
            return
        }

        // Esc cancels recording.
        if event.keyCode == 53 {
            coordinator?.onCancel()
            return
        }
        // Backspace/Delete clears the shortcut.
        if event.keyCode == 51 {
            coordinator?.onClear()
            return
        }

        guard let hotkey = Hotkey(event: event) else {
            NSSound.beep()
            return
        }
        coordinator?.onRecord(hotkey)
    }

    public override func flagsChanged(with event: NSEvent) {
        // While recording we want to capture modifier+key combinations, not bare
        // modifier presses, so we simply ignore standalone modifier changes.
    }
}
