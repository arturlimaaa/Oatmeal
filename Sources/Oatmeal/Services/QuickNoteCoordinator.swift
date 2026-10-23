import Foundation
import OatmealCore
import OatmealCapture
import OatmealAI
import OatmealPersistence

/// Orchestrates the Quick Note flow: create meeting → record → process → display.
///
/// This is the primary entry point for the Slice 1 user journey. It owns the
/// CaptureSession lifecycle and delegates post-recording work to MeetingPipeline.
@Observable
final class QuickNoteCoordinator: CaptureSessionDelegate {
    // Published state for UI binding
    private(set) var isRecording = false
    private(set) var recordingDuration: TimeInterval = 0
    private(set) var currentMeeting: Meeting?
    private(set) var captureHealth = CaptureHealth()
    private(set) var error: Error?

    let pipeline: MeetingPipeline

    /// Called after recording is stopped and pipeline processing completes (or is skipped).
    var onRecordingProcessed: (() async -> Void)?

    private let service: OatmealService
    private let captureSession = CaptureSession()
    private var recordingsDirectory: URL

    init(service: OatmealService, pipeline: MeetingPipeline) {
        self.service = service
        self.pipeline = pipeline

        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.recordingsDirectory = appSupport
            .appendingPathComponent("Oatmeal")
            .appendingPathComponent("Recordings")

        captureSession.delegate = self
    }

    /// Starts a new Quick Note: creates a meeting and begins recording.
    func startQuickNote() async {
        guard !isRecording else { return }
        error = nil

        // Reset capture session from any previous recording
        captureSession.reset()

        // Create a new meeting
        let meeting = Meeting(title: "Quick Note", source: .quickNote)
        currentMeeting = meeting

        do {
            try await service.saveMeeting(meeting)
        } catch {
            self.error = error
            return
        }

        // Start recording
        do {
            try await captureSession.startRecording(to: recordingsDirectory)
            isRecording = true
            currentMeeting?.state = .recording
            currentMeeting?.updatedAt = Date()
            if let meeting = currentMeeting {
                try? await service.saveMeeting(meeting)
            }
        } catch {
            self.error = error
            currentMeeting?.state = .failed
            currentMeeting?.updatedAt = Date()
            if let meeting = currentMeeting {
                try? await service.saveMeeting(meeting)
            }
        }
    }

    /// Stops recording and kicks off the processing pipeline.
    func stopRecording() async {
        guard isRecording else { return }

        do {
            let audioURL = try await captureSession.stopRecording()
            isRecording = false
            recordingDuration = captureSession.duration

            guard var meeting = currentMeeting else { return }

            meeting.state = .recorded
            meeting.updatedAt = Date()
            try? await service.saveMeeting(meeting)
            currentMeeting = meeting

            // Process in the background
            if let audioURL {
                Task {
                    let processed = await pipeline.process(meeting: meeting, audioURL: audioURL)
                    self.currentMeeting = processed
                    await self.onRecordingProcessed?()
                }
            } else {
                // No audio file — mark as processed with just raw notes
                meeting.state = .processed
                meeting.updatedAt = Date()
                try? await service.saveMeeting(meeting)
                currentMeeting = meeting
                await onRecordingProcessed?()
            }
        } catch {
            isRecording = false
            self.error = error
        }
    }

    /// Updates the raw notes for the current meeting (user typing during recording).
    func updateRawNotes(_ notes: String) async {
        guard var meeting = currentMeeting else { return }
        meeting.rawNotes = notes
        meeting.updatedAt = Date()
        currentMeeting = meeting
        try? await service.saveMeeting(meeting)
    }

    // MARK: - CaptureSessionDelegate

    nonisolated func captureSession(_ session: CaptureSession, didChangeState state: CaptureState) {
        // State tracking handled by startQuickNote/stopRecording
    }

    nonisolated func captureSession(_ session: CaptureSession, didUpdateHealth health: CaptureHealth) {
        Task { @MainActor in
            self.captureHealth = health
            self.recordingDuration = session.duration
        }
    }

    nonisolated func captureSession(_ session: CaptureSession, didFailWithError error: Error) {
        Task { @MainActor in
            self.error = error
            self.isRecording = false
        }
    }

    nonisolated func captureSession(_ session: CaptureSession, didFinishWritingTo url: URL) {
        // Handled in stopRecording
    }
}
