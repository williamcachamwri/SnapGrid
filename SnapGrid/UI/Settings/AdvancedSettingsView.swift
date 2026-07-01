import SwiftUI
import ApplicationServices

public struct AdvancedSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore

    public init() {}

    public var body: some View {
        VStack(spacing: 18) {
            snappingCard
            behaviorCard
            diagnosticsCard
        }
    }

    @ViewBuilder
    private var snappingCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Snapping")
            SettingsCard {
                VStack(spacing: 12) {
                    ToggleRow(
                        "Snap Animation",
                        subtitle: "Animate windows into their snapped position.",
                        icon: "wand.and.stars",
                        isOn: $settings.snapAnimation
                    )
                    Divider().background(Color.sgSeparator)
                    gapSlider
                }
            }
        }
    }

    @ViewBuilder
    private var gapSlider: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Snap Gap")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.sgPrimary)
                Text("Padding (in points) kept around snapped windows.")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.sgSecondary)
            }
            Spacer(minLength: 16)
            HStack(spacing: 10) {
                Slider(value: Binding(
                    get: { Double(settings.snapGap) },
                    set: { settings.snapGap = Int($0) }
                ), in: 0...24)
                .frame(maxWidth: 160)
                Text("\(settings.snapGap) px")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.sgSecondary)
                    .frame(width: 38, alignment: .trailing)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var behaviorCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Behavior")
            SettingsCard {
                VStack(spacing: 4) {
                    ToggleRow(
                        "Ignore Minimized Windows",
                        subtitle: "Skip windows that are minimized into the Dock.",
                        icon: "minus.rectangle",
                        isOn: $settings.ignoreMinimized
                    )
                    Divider().background(Color.sgSeparator)
                    ToggleRow(
                        "Restore Previous Frame",
                        subtitle: "Remember the original frame so it can be undone.",
                        icon: "arrow.uturn.backward",
                        isOn: $settings.restorePreviousFrame
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var diagnosticsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Diagnostics")
            SettingsCard {
                VStack(spacing: 4) {
                    ToggleRow(
                        "Debug Logging",
                        subtitle: "Show error alerts and write extra logs to Console.",
                        icon: "ladybug",
                        isOn: $settings.debugLogging
                    )
                    Divider().background(Color.sgSeparator)
                    SettingsRow(
                        "Export Diagnostics",
                        subtitle: "Save system details and your preferences for a bug report.",
                        icon: "square.and.arrow.down"
                    ) {
                        Button("Export…") { exportDiagnostics() }
                            .controlSize(.small)
                    }
                }
            }
        }
    }

    private func exportDiagnostics() {
        let panel = NSSavePanel()
        panel.title = "Export SnapGrid Diagnostics"
        panel.nameFieldStringValue = "snapgrid-diagnostics.txt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try DiagnosticsExporter.export(settings: settings).write(to: url, atomically: true, encoding: .utf8)
        } catch {
            NSSound.beep()
        }
    }
}

/// Builds a plain-text diagnostics report used by the Export Diagnostics button.
public enum DiagnosticsExporter {
    public static func export(settings: SettingsStore) -> String {
        var lines: [String] = []
        lines.append("SnapGrid Diagnostics")
        lines.append("====================")
        lines.append("Generated: \(Date())")
        lines.append("macOS: \(ProcessInfo.processInfo.operatingSystemVersionString)")
        lines.append("App Version: \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") ?? "?") (\(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") ?? "?"))")
        lines.append("Bundle ID: \(Bundle.main.bundleIdentifier ?? "?")")
        lines.append("")
        lines.append("Accessibility: \(AXIsProcessTrusted())")
        lines.append("Launch at login: \(LaunchAtLoginController.statusDescription)")
        lines.append("Attached screens: \(WindowManager.visibleScreenFrames().count)")
        lines.append("")
        lines.append("Preferences")
        lines.append("-----------")
        let snapshot = settings.snapshot()
        lines.append("appearance: \(snapshot.appearance.rawValue)")
        lines.append("language: \(snapshot.language.rawValue)")
        lines.append("launchAtLogin: \(snapshot.launchAtLogin)")
        lines.append("playSounds: \(snapshot.playSounds)")
        lines.append("snapAnimation: \(snapshot.snapAnimation)")
        lines.append("snapGap: \(snapshot.snapGap)")
        lines.append("ignoreMinimized: \(snapshot.ignoreMinimized)")
        lines.append("restorePreviousFrame: \(snapshot.restorePreviousFrame)")
        lines.append("debugLogging: \(snapshot.debugLogging)")
        lines.append("autoCheckUpdates: \(snapshot.autoCheckUpdates)")
        lines.append("updateChannel: \(snapshot.updateChannel.rawValue)")
        lines.append("enabledLayouts: \(snapshot.enabledLayouts.map(\.rawValue).sorted().joined(separator: ", "))")
        lines.append("")
        lines.append("Shortcuts")
        lines.append("---------")
        for action in SnapAction.allCases {
            let hotkey = settings.hotkey(for: action)
            lines.append("\(action.rawValue): \(hotkey.displayString) (enabled=\(hotkey.isEnabled))")
        }
        return lines.joined(separator: "\n")
    }
}
