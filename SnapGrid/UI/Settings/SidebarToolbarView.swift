import SwiftUI

/// The fixed top tab bar with icon + label entries and clear selected/hover
/// states, matching the reference macOS utility toolbar.
public struct SidebarToolbarView: View {
    @Binding private var selected: SettingsTab
    @State private var hovered: SettingsTab?

    public init(selected: Binding<SettingsTab>) {
        _selected = selected
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(SettingsTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Color.sgCardSecondary
                .opacity(0.6)
        )
    }

    @ViewBuilder
    private func tabButton(for tab: SettingsTab) -> some View {
        let isSelected = selected == tab
        let isHovered = hovered == tab

        Button {
            selected = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 16, weight: .regular))
                Text(tab.title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(isSelected ? Color.accentColor : Color.sgSecondary)
            .frame(width: 78, height: 46)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected
                          ? Color.accentColor.opacity(0.16)
                          : (isHovered ? Color.sgCardSecondary : Color.clear))
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            if hovering {
                hovered = tab
            } else if hovered == tab {
                hovered = nil
            }
        }
        .help(tab.title)
    }
}
