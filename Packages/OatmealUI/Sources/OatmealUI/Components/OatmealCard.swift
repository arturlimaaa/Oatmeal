import SwiftUI

public struct OatmealCard<Content: View>: View {
    let content: Content
    var padding: CGFloat

    public init(padding: CGFloat = OatmealSpacing.lg, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: OatmealRadii.lg))
            .oatmealShadow(OatmealShadows.subtle)
    }
}
