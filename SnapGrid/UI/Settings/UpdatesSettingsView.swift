import SwiftUI

public struct UpdatesSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    private let updater = SparkleUpdaterController.shared

    public init() {}

    public var body: some View {
        VStack(spacing: 18) {
            detailsCard
            optionsCard
        }
    }

    @ViewBuilder
    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Version")
            SettingsCard {
                SettingsRow("Current Version", subtitle: "Marketing version of SnapGrid.", icon: "tag") {
                    Text(updater.marketingVersion)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.sgPrimary)
                }
                Divider().background(Color.sgSeparator)
                SettingsRow("Build", subtitle: "Internal build number.", icon: "hammer") {
                    Text(updater.buildNumber)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.sgPrimary)
                }
                Divider().background(Color.sgSeparator)
                HStack {
                    Button("Check for Updates") {
                        updater.checkForUpdates(nil)
                    }
                    .controlSize(.small)
                    Spacer()
                    Text("Updates are delivered securely over Sparkle.")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sgSecondary)
                }
                .padding(.top, 8)
            }
        }
    }

    @ViewBuilder
    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Options")
            SettingsCard {
                VStack(spacing: 4) {
                    ToggleRow(
                        "Automatically Check for Updates",
                        subtitle: "Look for new versions in the background.",
                        icon: "arrow.triangle.2.circlepath.circle",
                        isOn: $settings.autoCheckUpdates
                    )
                    Divider().background(Color.sgSeparator)
                    PickerRow(
                        "Update Channel",
                        subtitle: "Choose between stable and beta releases.",
                        icon: "rectangle.connected.to.line.below",
                        selection: $settings.updateChannel
                    ) {
                        ForEach(UpdateChannel.allCases) { channel in
                            Text(channel.displayName).tag(channel)
                        }
                    }
                }
            }
        }
    }
}
