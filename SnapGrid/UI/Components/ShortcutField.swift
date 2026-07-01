import SwiftUI

/// A full shortcut row: action title/subtitle on the left, a tappable capture
/// field plus enable/disable and reset controls on the right. Records real
/// hotkeys through `ShortcutRecorderView` and persists them via `SettingsStore`.
public struct ShortcutField: View {
    public let action: SnapAction

    @EnvironmentObject private var settings: SettingsStore
    @State private var isRecording = false
    @State private var conflictWarning: String?

    public init(action: SnapAction) {
        self.action = action
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SettingsRow(action.displayName, subtitle: action.subtitle) {
                trailingControls
            }

            if let conflictWarning {
                Text(conflictWarning)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.red)
                    .padding(.leading, 30)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: conflictWarning)
    }

    // MARK: - Trailing controls

    @ViewBuilder
    private var trailingControls: some View {
        let effective = settings.hotkey(for: action)
        HStack(spacing: 8) {
            ShortcutRecorderView(
                isRecording: isRecording,
                placeholder: effective.isEnabled ? effective.displayString : "Disabled",
                onRecord: { commit($0) },
                onCancel: { withAnimation { isRecording = false } },
                onClear: { disable() },
                onTap: { startRecording() }
            )
            .frame(width: 132, height: 26)

            Button(action: setEnabledToggle) {
                Image(systemName: effective.isEnabled ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(effective.isEnabled ? .accentColor : Color.sgSecondary)
            }
            .buttonStyle(.borderless)
            .help(effective.isEnabled ? "Disable this shortcut" : "Enable this shortcut")

            if ShortcutDefinition.hasDefault(action) || settings.persistedHotkeys()[action] != nil {
                Button(action: reset) {
                    Image(systemName: "arrow.counterclockwise")
                        .foregroundStyle(Color.sgSecondary)
                }
                .buttonStyle(.borderless)
                .help("Reset to default")
            }
        }
    }

    // MARK: - Actions

    private func startRecording() {
        conflictWarning = nil
        isRecording = true
    }

    private func commit(_ recorded: Hotkey) {
        let conflicts = ShortcutConflictDetector.conflicts(
            for: recorded,
            excluding: action,
            in: settings.allHotkeys
        )
        if conflicts.isEmpty {
            var cleaned = recorded
            cleaned.isEnabled = true
            settings.setHotkey(cleaned, for: action)
            isRecording = false
            conflictWarning = nil
        } else {
            conflictWarning = "Conflict with: " + conflicts.map(\.displayName).joined(separator: ", ")
            isRecording = false
            NSSound.beep()
        }
    }

    private func disable() {
        var current = settings.hotkey(for: action)
        current.isEnabled = false
        settings.setHotkey(current, for: action)
        isRecording = false
        conflictWarning = nil
    }

    private func setEnabledToggle() {
        var current = settings.hotkey(for: action)
        current.isEnabled.toggle()
        settings.setHotkey(current, for: action)
    }

    private func reset() {
        settings.setHotkey(nil, for: action)
        conflictWarning = nil
    }
}
