import SwiftUI

/// A settings row that hosts a right-aligned menu `Picker`.
public struct PickerRow<SelectionValue: Hashable, Content: View>: View {
    private let title: String
    private let subtitle: String?
    private let icon: String?
    @Binding private var selection: SelectionValue
    private let content: Content

    public init(
        _ title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self._selection = selection
        self.content = content()
    }

    public var body: some View {
        SettingsRow(title, subtitle: subtitle, icon: icon) {
            Picker("", selection: $selection) {
                content
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .controlSize(.small)
            .frame(maxWidth: 180)
        }
    }
}
