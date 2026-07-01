import SwiftUI
import UniformTypeIdentifiers

public struct GeneralSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore

    public init() {}

    public var body: some View {
        VStack(spacing: 18) {
            startupCard
            appearanceCard
            storageCard
        }
    }

    // MARK: - Startup

    @ViewBuilder
    private var startupCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Startup")
            SettingsCard {
                VStack(spacing: 4) {
                    ToggleRow(
                        "Start at Login",
                        subtitle: "Launch SnapGrid when you log in.",
                        icon: "power",
                        isOn: $settings.launchAtLogin
                    )
                    Divider().background(Color.sgSeparator)
                    ToggleRow(
                        "Play Sounds",
                        subtitle: "Play a subtle sound when a window snaps.",
                        icon: "speaker.wave.2",
                        isOn: $settings.playSounds
                    )
                }
            }
        }
    }

    // MARK: - Appearance

    @ViewBuilder
    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Appearance")
            SettingsCard {
                VStack(spacing: 14) {
                    PickerRow(
                        "App Language",
                        subtitle: "Choose the interface language.",
                        icon: "globe",
                        selection: $settings.language
                    ) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.displayName).tag(language)
                        }
                    }

                    Divider().background(Color.sgSeparator)

                    HStack(alignment: .top, spacing: 18) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Theme")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color.sgPrimary)
                            Text("Switch between light, dark, or follow the system.")
                                .font(.system(size: 11))
                                .foregroundStyle(Color.sgSecondary)
                        }
                        Spacer(minLength: 12)
                        HStack(spacing: 10) {
                            ForEach(AppearanceMode.allCases) { mode in
                                ThemePreviewCard(mode: mode, isSelected: settings.appearance == mode) {
                                    settings.appearance = mode
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Storage

    @ViewBuilder
    private var storageCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Storage")
            SettingsCard {
                SettingsRow(
                    "Configuration",
                    subtitle: "Export your current SnapGrid settings to a file.",
                    icon: "square.and.arrow.up"
                ) {
                    Button("Export…") { exportSettings() }
                        .controlSize(.small)
                }
                Divider().background(Color.sgSeparator)
                SettingsRow(
                    "Reset",
                    subtitle: "Restore every preference and shortcut to its default.",
                    icon: "arrow.counterclockwise.circle"
                ) {
                    Button(role: .destructive) {
                        settings.reset()
                    } label: {
                        Text("Reset Settings")
                    }
                    .controlSize(.small)
                }
            }
        }
    }

    private func exportSettings() {
        let panel = NSSavePanel()
        panel.title = "Export SnapGrid Settings"
        panel.nameFieldStringValue = "SnapGrid-settings.json"
        panel.allowedContentTypes = [UTType.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try settings.exportJSON()
            try data.write(to: url)
        } catch {
            NSSound.beep()
        }
    }
}
