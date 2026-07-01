import SwiftUI

/// A small, selectable window mock used by the Appearance theme picker.
public struct ThemePreviewCard: View {
    public let mode: AppearanceMode
    public let isSelected: Bool
    public let action: () -> Void

    public init(mode: AppearanceMode, isSelected: Bool, action: @escaping () -> Void) {
        self.mode = mode
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                preview
                Text(mode.displayName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.sgPrimary)
                Image(systemName: mode.systemImage)
                    .font(.system(size: 10))
                    .foregroundStyle(Color.sgSecondary)
            }
            .padding(10)
            .frame(width: 96, height: 84)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.sgCardSecondary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var preview: some View {
        let isDark = mode == .dark
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(isDark ? Color.black : Color.white)
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(isDark ? Color(red: 0.18, green: 0.18, blue: 0.2) : Color(red: 0.9, green: 0.91, blue: 0.93))
                    .frame(height: 8)
                HStack(spacing: 4) {
                    block(isDark ? Color(red: 0.24, green: 0.24, blue: 0.26) : Color(red: 0.82, green: 0.83, blue: 0.86))
                    block(isDark ? Color(red: 0.30, green: 0.30, blue: 0.33) : Color(red: 0.72, green: 0.73, blue: 0.77))
                }
                .padding(4)
            }
        }
        .frame(width: 60, height: 40)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.1), lineWidth: 1)
        )
    }

    private func block(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(color)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
