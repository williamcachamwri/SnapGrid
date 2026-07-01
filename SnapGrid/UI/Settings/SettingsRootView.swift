import SwiftUI

/// The seven top-level tabs in the Settings window.
public enum SettingsTab: String, CaseIterable, Identifiable, Hashable {
    case general
    case layouts
    case shortcuts
    case permissions
    case updates
    case advanced
    case about

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .general: return "General"
        case .layouts: return "Layouts"
        case .shortcuts: return "Shortcuts"
        case .permissions: return "Permissions"
        case .updates: return "Updates"
        case .advanced: return "Advanced"
        case .about: return "About"
        }
    }

    public var systemImage: String {
        switch self {
        case .general: return "gearshape.fill"
        case .layouts: return "rectangle.split.2x1.fill"
        case .shortcuts: return "keyboard"
        case .permissions: return "lock.shield.fill"
        case .updates: return "arrow.triangle.2.circlepath"
        case .advanced: return "slider.horizontal.3"
        case .about: return "info.circle.fill"
        }
    }
}

/// Root of the Settings window: a fixed top tab bar plus a scrollable content
/// area that swaps per selected tab.
public struct SettingsRootView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var selected: SettingsTab

    public init(initialTab: SettingsTab = .general) {
        _selected = State(initialValue: initialTab)
    }

    public var body: some View {
        VStack(spacing: 0) {
            SidebarToolbarView(selected: $selected)
            Rectangle()
                .fill(Color.sgSeparator)
                .frame(height: 1)
            ScrollView {
                content
                    .padding(.vertical, 20)
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity)
            }
        }
        .background(Color.sgBackground)
        .frame(minWidth: 720, minHeight: 540)
    }

    @ViewBuilder
    private var content: some View {
        VStack(spacing: 18) {
            switch selected {
            case .general:
                GeneralSettingsView()
            case .layouts:
                LayoutsSettingsView()
            case .shortcuts:
                ShortcutsSettingsView()
            case .permissions:
                PermissionsSettingsView()
            case .updates:
                UpdatesSettingsView()
            case .advanced:
                AdvancedSettingsView()
            case .about:
                AboutSettingsView()
            }
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
    }
}
