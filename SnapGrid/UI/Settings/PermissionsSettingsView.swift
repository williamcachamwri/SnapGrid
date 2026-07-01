import SwiftUI

public struct PermissionsSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var accessGranted = AccessibilityPermissionService.shared.isGranted
    @State private var screenStatus = ScreenRecordingPermissionService.shared.status
    @State private var loginStatus = LaunchAtLoginController.statusDescription

    private let accessibility = AccessibilityPermissionService.shared
    private let screenRecording = ScreenRecordingPermissionService.shared

    public init() {}

    public var body: some View {
        VStack(spacing: 18) {
            if !accessGranted {
                warningCard
            }
            accessibilityCard
            screenRecordingCard
            loginCard
        }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
            refresh()
        }
    }

    // MARK: - Warning

    @ViewBuilder
    private var warningCard: some View {
        SettingsCard {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Accessibility permission required")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.sgPrimary)
                    Text("SnapGrid needs Accessibility access to move and resize other apps' windows. Grant it in System Settings, then relaunch the app.")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.sgSecondary)
                }
                Spacer(minLength: 0)
                Button("Open Settings") {
                    accessibility.openSystemSettings()
                }
                .controlSize(.small)
            }
        }
    }

    // MARK: - Accessibility

    @ViewBuilder
    private var accessibilityCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Accessibility")
            SettingsCard {
                SettingsRow(
                    "Accessibility Permission",
                    subtitle: "Required to control windows of other applications.",
                    icon: "person.crop.circle.badge.checkmark"
                ) {
                    PermissionStatusBadge(accessGranted ? .granted : .required)
                }
                Divider().background(Color.sgSeparator)
                HStack {
                    Button("Open Accessibility Settings") {
                        accessibility.openSystemSettings()
                    }
                    .controlSize(.small)
                    Spacer()
                    Button("Recheck Permissions") {
                        refresh()
                    }
                    .controlSize(.small)
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: - Screen Recording

    @ViewBuilder
    private var screenRecordingCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Screen Recording")
            SettingsCard {
                SettingsRow(
                    "Screen Recording Permission",
                    subtitle: "Optional. Needed only if a window preview overlay is added later.",
                    icon: "rectangle.dashed"
                ) {
                    PermissionStatusBadge(screenBadge)
                }
                Divider().background(Color.sgSeparator)
                Button("Open Screen Recording Settings") {
                    screenRecording.openSystemSettings()
                }
                .controlSize(.small)
                .padding(.top, 4)
            }
        }
    }

    // MARK: - Launch at login

    @ViewBuilder
    private var loginCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Launch at Login")
            SettingsCard {
                SettingsRow(
                    "Login Helper",
                    subtitle: "Managed through the system Service Management framework.",
                    icon: "person.crop.circle.badge.questionmark"
                ) {
                    Text(loginStatus)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.sgSecondary)
                }
            }
        }
    }

    // MARK: - Helpers

    private var screenBadge: PermissionStatusBadge.Kind {
        switch screenStatus {
        case .granted: return .granted
        case .denied: return .required
        case .unknown: return .optional
        }
    }

    private func refresh() {
        accessGranted = accessibility.isGranted
        screenStatus = screenRecording.status
        loginStatus = LaunchAtLoginController.statusDescription
    }
}
