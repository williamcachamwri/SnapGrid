import SwiftUI

public struct LayoutsSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore

    public init() {}

    private var layoutActions: [SnapAction] {
        SnapAction.allCases.filter(\.isLayout)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader("Layouts")
            SettingsCard {
                VStack(spacing: 0) {
                    ForEach(Array(layoutActions.enumerated()), id: \.element) { index, action in
                        if index > 0 {
                            Divider().background(Color.sgSeparator)
                        }
                        layoutRow(action)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func layoutRow(_ action: SnapAction) -> some View {
        HStack(spacing: 12) {
            LayoutPreviewView(action: action, isEnabled: settings.enabledLayouts.contains(action))
                .frame(width: 30, height: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(action.displayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.sgPrimary)
                Text(action.subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.sgSecondary)
            }
            Spacer(minLength: 12)
            Toggle("", isOn: binding(for: action))
                .labelsHidden()
                .controlSize(.small)
        }
        .padding(.vertical, 4)
    }

    private func binding(for action: SnapAction) -> Binding<Bool> {
        Binding(
            get: { settings.enabledLayouts.contains(action) },
            set: { newValue in
                if newValue {
                    settings.enabledLayouts.insert(action)
                } else {
                    settings.enabledLayouts.remove(action)
                }
            }
        )
    }
}
