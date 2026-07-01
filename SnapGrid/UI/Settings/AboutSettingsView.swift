import SwiftUI

public enum AppLinks {
    public static let repository = "https://github.com/williamcachamwri/SnapGrid"
    public static let issues = "https://github.com/williamcachamwri/SnapGrid/issues"
}

public struct AboutSettingsView: View {
    private let updater = SparkleUpdaterController.shared

    public init() {}

    public var body: some View {
        VStack(spacing: 18) {
            headerCard
            linksCard
            creditsCard
        }
    }

    @ViewBuilder
    private var headerCard: some View {
        SettingsCard {
            HStack(spacing: 16) {
                appIcon
                VStack(alignment: .leading, spacing: 6) {
                    Text("SnapGrid")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.sgPrimary)
                    Text("Version \(updater.marketingVersion) (\(updater.buildNumber))")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sgSecondary)
                    Text("Window snapping for macOS, inspired by Windows Snap Layouts.")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.sgSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
    }

    @ViewBuilder
    private var appIcon: some View {
        let icon = NSApp.applicationIconImage
        Image(nsImage: icon)
            .resizable()
            .interpolation(.high)
            .frame(width: 72, height: 72)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.sgSeparator, lineWidth: 1)
            )
    }

    @ViewBuilder
    private var linksCard: some View {
        SettingsCard {
            SettingsRow("Source Code", subtitle: "View the repository and report issues.", icon: "curlybraces") {
                Button("Open GitHub") { open(AppLinks.repository) }
                    .controlSize(.small)
            }
            Divider().background(Color.sgSeparator)
            SettingsRow("License", subtitle: "Released under the MIT License.", icon: "doc.text") {
                Text("MIT")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.sgPrimary)
            }
        }
    }

    @ViewBuilder
    private var creditsCard: some View {
        SettingsCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.pink)
                    .font(.system(size: 14))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Credits")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.sgPrimary)
                    Text("Built with SwiftUI, AppKit, the Accessibility API and Sparkle. Auto-update powered by Sparkle.")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sgSecondary)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func open(_ urlString: String) {
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}
