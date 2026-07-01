import SwiftUI

/// A grouped, rounded card that hosts one or more settings rows. Matches the
/// large-radius dark card style from the reference design.
public struct SettingsCard<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder _ content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(AppTheme.contentPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .fill(Color.sgCard)
            )
    }
}

/// A bold section title rendered above a card.
public struct SectionHeader: View {
    private let title: String

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Color.sgPrimary)
            .padding(.bottom, 6)
            .padding(.top, 4)
    }
}
