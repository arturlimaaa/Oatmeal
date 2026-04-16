import SwiftUI

public enum OatmealShadows {
    public static let subtle = ShadowStyle(color: .black.opacity(0.06), radius: 2, y: 1)
    public static let medium = ShadowStyle(color: .black.opacity(0.1), radius: 8, y: 4)
    public static let elevated = ShadowStyle(color: .black.opacity(0.15), radius: 16, y: 8)
}

public struct ShadowStyle {
    public let color: Color
    public let radius: CGFloat
    public let y: CGFloat

    public init(color: Color, radius: CGFloat, y: CGFloat) {
        self.color = color
        self.radius = radius
        self.y = y
    }
}

public extension View {
    func oatmealShadow(_ style: ShadowStyle) -> some View {
        self.shadow(color: style.color, radius: style.radius, x: 0, y: style.y)
    }
}
