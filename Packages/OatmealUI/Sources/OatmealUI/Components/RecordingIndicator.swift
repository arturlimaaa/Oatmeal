import SwiftUI

public struct RecordingIndicator: View {
    let duration: TimeInterval
    @State private var isPulsing = false

    public init(duration: TimeInterval) {
        self.duration = duration
    }

    public var body: some View {
        HStack(spacing: OatmealSpacing.sm) {
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)
                .opacity(isPulsing ? 0.4 : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isPulsing)

            Text(formattedDuration)
                .font(OatmealTypography.mono)
                .foregroundStyle(Color(nsColor: .labelColor))
                .monospacedDigit()
        }
        .padding(.horizontal, OatmealSpacing.md)
        .padding(.vertical, OatmealSpacing.xs)
        .background(Color.red.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: OatmealRadii.full))
        .onAppear { isPulsing = true }
    }

    private var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
