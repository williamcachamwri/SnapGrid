import SwiftUI

/// A settings row that hosts a right-aligned `Toggle`.
public struct ToggleRow: View {
    private let title: String
    private let subtitle: String?
    private let icon: String?
    @Binding private var isOn: Bool

    public init(
        _ title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        isOn: Binding<Bool>
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self._isOn = isOn
    }

    public var body: some View {
        SettingsRow(title, subtitle: subtitle, icon: icon) {
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .controlSize(.small)
        }
    }
}
