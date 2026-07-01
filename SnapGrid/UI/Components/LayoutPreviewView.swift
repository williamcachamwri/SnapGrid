import SwiftUI

/// A miniature screen rectangle with the snap region for `action` highlighted,
/// used in the Layouts tab and (optionally) the Shortcuts tab.
public struct LayoutPreviewView: View {
    public let action: SnapAction
    public let isEnabled: Bool

    public init(action: SnapAction, isEnabled: Bool = true) {
        self.action = action
        self.isEnabled = isEnabled
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .stroke(Color.sgSeparator, lineWidth: 1)
                region(size: size)
                    .fill(isEnabled ? Color.accentColor.opacity(0.85) : Color.sgTertiary)
                    .padding(2)
            }
        }
        .aspectRatio(1.4, contentMode: .fit)
        .frame(width: 30, height: 22)
    }

    @ViewBuilder
    private func region(size: CGSize) -> some View {
        let halfW = size.width / 2
        let halfH = size.height / 2
        switch action {
        case .maximize, .restore:
            Rectangle()
        case .leftHalf:
            Rectangle().frame(width: halfW, height: size.height)
        case .rightHalf:
            Rectangle().frame(width: halfW, height: size.height).padding(.leading, halfW)
        case .topHalf:
            Rectangle().frame(width: size.width, height: halfH)
        case .bottomHalf:
            Rectangle().frame(width: size.width, height: halfH).padding(.top, halfH)
        case .topLeft:
            Rectangle().frame(width: halfW, height: halfH)
        case .topRight:
            Rectangle().frame(width: halfW, height: halfH).padding(.leading, halfW)
        case .bottomLeft:
            Rectangle().frame(width: halfW, height: halfH).padding(.top, halfH)
        case .bottomRight:
            Rectangle().frame(width: halfW, height: halfH).padding(.leading, halfW).padding(.top, halfH)
        case .center:
            Rectangle().frame(width: halfW, height: halfH).padding(.leading, halfW / 2).padding(.top, halfH / 2)
        }
    }
}
