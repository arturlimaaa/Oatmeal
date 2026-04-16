import SwiftUI
import OatmealCore
import OatmealUI
import OatmealCapture

/// View shown during an active recording session.
///
/// Displays the recording indicator with live duration, a text editor for
/// raw notes, and the stop button. This is the primary recording UX.
struct RecordingView: View {
    let coordinator: QuickNoteCoordinator
    @State private var rawNotes: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Recording header
            HStack {
                RecordingIndicator(duration: coordinator.recordingDuration)

                Spacer()

                // Audio level indicator
                audioLevelBar

                Spacer()

                Button {
                    Task { await coordinator.stopRecording() }
                } label: {
                    Label("Stop", systemImage: "stop.circle.fill")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red.opacity(0.15))
                .foregroundStyle(.red)
                .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            .padding(OatmealSpacing.md)
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            // Note-taking area
            VStack(alignment: .leading, spacing: OatmealSpacing.sm) {
                Text("Type your notes while recording — they'll be merged with the transcript.")
                    .font(OatmealTypography.caption)
                    .foregroundStyle(OatmealColors.textTertiary)

                TextEditor(text: $rawNotes)
                    .font(OatmealTypography.noteBody)
                    .scrollContentBackground(.hidden)
                    .frame(maxWidth: OatmealTypography.maxReadingWidth)
                    .onChange(of: rawNotes) { _, newValue in
                        Task { await coordinator.updateRawNotes(newValue) }
                    }
            }
            .padding(OatmealSpacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var audioLevelBar: some View {
        HStack(spacing: 2) {
            ForEach(0..<8, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(barColor(for: i))
                    .frame(width: 3, height: barHeight(for: i))
            }
        }
        .frame(height: 16)
    }

    private func barHeight(for index: Int) -> CGFloat {
        let level = coordinator.captureHealth.averageLevel
        let threshold = Float(index) / 8.0
        return level > threshold ? CGFloat(6 + index * 1) : 3
    }

    private func barColor(for index: Int) -> Color {
        let level = coordinator.captureHealth.averageLevel
        let threshold = Float(index) / 8.0
        if level > threshold {
            return index < 5 ? .green : index < 7 ? .yellow : .red
        }
        return Color(nsColor: .quaternaryLabelColor)
    }
}
