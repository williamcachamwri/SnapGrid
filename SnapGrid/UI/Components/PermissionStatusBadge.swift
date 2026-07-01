import SwiftUI

/// A colored status pill used in the Permissions tab.
public struct PermissionStatusBadge: View {
    public enum Kind {
        case granted
        case required
        case optional
        case unknown

        var title: String {
            switch self {
            case .granted: return "Granted"
            case .required: return "Required"
            case .optional: return "Optional"
            case .unknown: return "Unknown"
            }
        }

        var color: Color {
            switch self {
            case .granted: return .green
            case .required: return .orange
            case .optional: return .accentColor
            case .unknown: return .secondary
            }
        }
    }

    public let kind: Kind

    public init(_ kind: Kind) {
        self.kind = kind
    }

    public var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(kind.color)
                .frame(width: 7, height: 7)
            Text(kind.title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.sgPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            Capsule().fill(kind.color.opacity(0.18))
        )
        .overlay(
            Capsule().stroke(kind.color.opacity(0.4), lineWidth: 1)
        )
    }
}
