import SwiftUI

public struct ShortcutsSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore

    public init() {}

    private var conflicts: [ShortcutConflict] {
        ShortcutConflictDetector.conflicts(in: settings.allHotkeys)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if !conflicts.isEmpty {
                conflictsCard
            }

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    SectionHeader("Global Shortcuts")
                    Spacer()
                    Button("Reset Defaults") {
                        settings.resetShortcutsToDefaults()
                    }
                    .controlSize(.small)
                }

                SettingsCard {
                    VStack(spacing: 0) {
                        ForEach(Array(SnapAction.allCases.enumerated()), id: \.element) { index, action in
                            if index > 0 {
                                Divider().background(Color.sgSeparator)
                            }
                            ShortcutField(action: action)
                                .padding(.vertical, 2)
                        }
                    }
                }
            }

            Text("Click a shortcut field, then press the key combination you want. Press Esc to cancel, or Backspace to clear.")
                .font(.system(size: 11))
                .foregroundStyle(Color.sgSecondary)
        }
    }

    @ViewBuilder
    private var conflictsCard: some View {
        SettingsCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Shortcut Conflicts")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.sgPrimary)
                    ForEach(conflicts, id: \.keyCode) { conflict in
                        Text("• \(conflict.actions.map(\.displayName).joined(separator: ", ")) share the same keys.")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.sgSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}
