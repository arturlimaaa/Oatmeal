import Foundation
import OatmealCore
import OatmealAI
import OatmealPersistence

/// Processes a recorded meeting through the transcription → enhancement → save pipeline.
///
/// Each stage updates the meeting state in persistence and reports progress.
/// If any stage fails, the meeting is marked as failed but prior work is preserved.
@Observable
final class MeetingPipeline {
    enum Stage: String, CaseIterable {
        case transcription = "Transcribing audio"
        case enhancement = "Enhancing notes"
        case saving = "Saving results"

        static var stageNames: [String] { allCases.map(\.rawValue) }
    }

    private(set) var isProcessing = false
    private(set) var currentStage: Stage?
    private(set) var completedStages: [Stage] = []
    private(set) var error: Error?

    private let service: OatmealService
    private let transcriptionService: TranscriptionService?
    private let llmProvider: LLMProvider?

    init(service: OatmealService, transcriptionService: TranscriptionService?, llmProvider: LLMProvider?) {
        self.service = service
        self.transcriptionService = transcriptionService
        self.llmProvider = llmProvider
    }

    /// Processes a meeting from recorded audio through to enhanced note.
    /// Returns the updated meeting.
    @discardableResult
    func process(meeting: Meeting, audioURL: URL) async -> Meeting {
        var meeting = meeting
        isProcessing = true
        completedStages = []
        error = nil

        // Mark as processing
        meeting.state = .processing
        meeting.updatedAt = Date()
        try? await service.saveMeeting(meeting)

        // Stage 1: Transcription
        currentStage = .transcription
        if let transcriptionService {
            do {
                let transcript = try await transcriptionService.transcribe(audioURL: audioURL)
                meeting.transcript = VersionedArtifact(transcript)
                meeting.updatedAt = Date()
                try? await service.saveMeeting(meeting)
                completedStages.append(.transcription)
            } catch {
                self.error = error
                meeting.state = .failed
                meeting.updatedAt = Date()
                try? await service.saveMeeting(meeting)
                isProcessing = false
                currentStage = nil
                return meeting
            }
        } else {
            // No transcription service — skip but note it
            completedStages.append(.transcription)
        }

        // Stage 2: Note Enhancement
        currentStage = .enhancement
        if let llmProvider {
            do {
                let enhanced = try await enhanceNote(meeting: meeting, provider: llmProvider)
                meeting.enhancedNote = VersionedArtifact(enhanced)
                meeting.updatedAt = Date()
                try? await service.saveMeeting(meeting)
                completedStages.append(.enhancement)
            } catch {
                self.error = error
                meeting.state = .failed
                meeting.updatedAt = Date()
                try? await service.saveMeeting(meeting)
                isProcessing = false
                currentStage = nil
                return meeting
            }
        } else {
            // No LLM provider — use raw notes as the enhanced note
            if !meeting.rawNotes.isEmpty {
                meeting.enhancedNote = VersionedArtifact(meeting.rawNotes)
            } else if let transcript = meeting.transcript?.current {
                let plainText = transcript.segments.map(\.text).joined(separator: "\n")
                meeting.enhancedNote = VersionedArtifact(plainText)
            }
            meeting.updatedAt = Date()
            try? await service.saveMeeting(meeting)
            completedStages.append(.enhancement)
        }

        // Stage 3: Final save
        currentStage = .saving
        meeting.state = .processed
        meeting.updatedAt = Date()
        try? await service.saveMeeting(meeting)
        completedStages.append(.saving)

        isProcessing = false
        currentStage = nil
        return meeting
    }

    // MARK: - Private

    private func enhanceNote(meeting: Meeting, provider: LLMProvider) async throws -> String {
        let template = NoteEnhancementV1()

        let transcriptText = meeting.transcript?.current.segments
            .map { segment in
                let speaker = segment.speakerLabel ?? "Speaker"
                return "[\(speaker)] \(segment.text)"
            }
            .joined(separator: "\n") ?? ""

        let context = PromptContext(
            transcript: transcriptText,
            rawNotes: meeting.rawNotes,
            meetingTitle: meeting.title,
            attendees: meeting.attendees.map(\.name)
        )

        let request = CompletionRequest(
            systemPrompt: template.systemPrompt(),
            userPrompt: template.userPrompt(context: context)
        )

        let response = try await provider.complete(request)
        let output = try template.parseResponse(response.text)

        // Format the enhanced note as readable text
        var result = "# \(output.title)\n\n"
        result += "*\(output.summary)*\n\n"
        for section in output.sections {
            result += "## \(section.heading)\n\n\(section.content)\n\n"
        }
        return result
    }
}
