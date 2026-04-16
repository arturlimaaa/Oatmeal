import SwiftUI
import OatmealCore
import OatmealUI

/// Displays a meeting's enhanced note, raw notes, and transcript.
///
/// Shows processing state with progress indicator while the pipeline runs.
/// Once processed, renders the enhanced note as the primary content with
/// raw transcript available in a disclosure group.
struct MeetingDetailView: View {
    let meeting: Meeting
    let pipeline: MeetingPipeline?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OatmealSpacing.lg) {
                // Header
                header

                Divider()

                // Processing state
                if meeting.state == .processing || meeting.state == .recording || meeting.state == .recorded {
                    processingView
                } else if meeting.state == .failed {
                    failedView
                } else {
                    // Note content
                    noteContent
                }

                // Transcript section
                if let transcript = meeting.transcript?.current, !transcript.segments.isEmpty {
                    transcriptSection(transcript)
                }
            }
            .padding(OatmealSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - Subviews

    private var header: some View {
        VStack(alignment: .leading, spacing: OatmealSpacing.xs) {
            Text(meeting.title)
                .font(OatmealTypography.title)

            HStack(spacing: OatmealSpacing.sm) {
                OatmealBadge(meeting.source.displayName, variant: .neutral)

                OatmealBadge(meeting.state.displayName, variant: meeting.state.badgeVariant)

                Spacer()

                Text(meeting.createdAt, style: .date)
                    .font(OatmealTypography.caption)
                    .foregroundStyle(OatmealColors.textSecondary)

                Text(meeting.createdAt, style: .time)
                    .font(OatmealTypography.caption)
                    .foregroundStyle(OatmealColors.textSecondary)
            }
        }
    }

    private var processingView: some View {
        VStack(spacing: OatmealSpacing.md) {
            if let pipeline, pipeline.isProcessing {
                ProgressStageView(
                    stages: MeetingPipeline.Stage.stageNames,
                    completedStages: Set(pipeline.completedStages.map(\.rawValue)),
                    currentStage: pipeline.currentStage?.rawValue
                )
            } else {
                ProgressView()
                    .controlSize(.large)
                Text(meeting.state == .recording ? "Recording in progress..." : "Waiting to process...")
                    .font(OatmealTypography.body)
                    .foregroundStyle(OatmealColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, OatmealSpacing.xxl)
    }

    private var failedView: some View {
        VStack(spacing: OatmealSpacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 32))
                .foregroundStyle(.orange)

            Text("Processing failed")
                .font(OatmealTypography.headline)

            if let error = pipeline?.error {
                Text(error.localizedDescription)
                    .font(OatmealTypography.caption)
                    .foregroundStyle(OatmealColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, OatmealSpacing.xxl)
    }

    @ViewBuilder
    private var noteContent: some View {
        if let enhancedNote = meeting.enhancedNote?.current, !enhancedNote.isEmpty {
            Text(try! AttributedString(markdown: enhancedNote))
                .font(OatmealTypography.noteBody)
                .textSelection(.enabled)
                .frame(maxWidth: OatmealTypography.maxReadingWidth, alignment: .leading)
        } else if !meeting.rawNotes.isEmpty {
            Text(meeting.rawNotes)
                .font(OatmealTypography.noteBody)
                .textSelection(.enabled)
                .frame(maxWidth: OatmealTypography.maxReadingWidth, alignment: .leading)
        } else {
            Text("No notes yet")
                .font(OatmealTypography.body)
                .foregroundStyle(OatmealColors.textTertiary)
        }
    }

    private func transcriptSection(_ transcript: Transcript) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: OatmealSpacing.sm) {
                ForEach(transcript.segments) { segment in
                    HStack(alignment: .top, spacing: OatmealSpacing.sm) {
                        Text(formatTime(segment.startTime))
                            .font(OatmealTypography.caption)
                            .foregroundStyle(OatmealColors.textTertiary)
                            .frame(width: 50, alignment: .trailing)

                        Text(segment.text)
                            .font(OatmealTypography.body)
                            .textSelection(.enabled)
                    }
                }
            }
            .padding(.top, OatmealSpacing.sm)
        } label: {
            Label("Transcript (\(transcript.segments.count) segments)", systemImage: "waveform")
                .font(OatmealTypography.headline)
        }
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}

// MARK: - Display Helpers

private extension MeetingSource {
    var displayName: String {
        switch self {
        case .quickNote: return "Quick Note"
        case .calendar: return "Calendar"
        case .detected: return "Detected"
        }
    }
}

private extension MeetingState {
    var displayName: String {
        switch self {
        case .created: return "Created"
        case .recording: return "Recording"
        case .recorded: return "Recorded"
        case .processing: return "Processing"
        case .processed: return "Done"
        case .failed: return "Failed"
        }
    }

    var badgeVariant: BadgeVariant {
        switch self {
        case .created: return .neutral
        case .recording: return .warning
        case .recorded: return .neutral
        case .processing: return .accent
        case .processed: return .success
        case .failed: return .error
        }
    }
}
