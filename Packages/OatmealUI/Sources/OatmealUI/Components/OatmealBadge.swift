import SwiftUI

public enum BadgeVariant {
    case neutral
    case accent
    case success
    case warning
    case error
    case recording

    var backgroundColor: Color {
        switch self {
        case .neutral: return Color(nsColor: .quaternaryLabelColor)
        case .accent: return Color.blue.opacity(0.15)
        case .success: return Color.green.opacity(0.15)
        case .warning: return Color.orange.opacity(0.15)
        case .error: return Color.red.opacity(0.15)
        case .recording: return Color.red.opacity(0.2)
        }
    }

    var foregroundColor: Color {
        switch self {
        case .neutral: return Color(nsColor: .secondaryLabelColor)
        case .accent: return .blue
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        case .recording: return .red
        }
    }
}

public struct OatmealBadge: View {
    let text: String
    let variant: BadgeVariant

    public init(_ text: String, variant: BadgeVariant = .neutral) {
        self.text = text
        self.variant = variant
    }

    public var body: some View {
        Text(text)
            .font(OatmealTypography.badge)
            .padding(.horizontal, OatmealSpacing.sm)
            .padding(.vertical, OatmealSpacing.xxs)
            .background(variant.backgroundColor)
            .foregroundStyle(variant.foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: OatmealRadii.full))
    }
}
