import Testing
import Foundation
@testable import OatmealPersistence
import OatmealCore

/// End-to-end tests for the Quick Note happy path.
///
/// Validates the complete lifecycle: create meeting → update state through
/// recording → save transcript → save enhanced note → verify persistence
/// round-trips correctly at each stage.
@Suite("Quick Note Flow Tests")
struct QuickNoteFlowTests {

    private func makeService() throws -> GRDBService {
        let db = try DatabaseManager.inMemory()
        return GRDBService(database: db)
    }

    @Test("Full Quick Note lifecycle: created → recording → recorded → processing → processed")
    func fullLifecycle() async throws {
        let service = try makeService()

        // 1. Create a Quick Note meeting
        var meeting = Meeting(title: "Quick Note", source: .quickNote)
        #expect(meeting.state == .created)
        try await service.saveMeeting(meeting)

        // 2. Transition to recording
        meeting.state = .recording
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched1 = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched1?.state == .recording)

        // 3. Stop recording → recorded
        meeting.state = .recorded
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        // 4. Add transcript → processing
        meeting.state = .processing
        let transcript = Transcript(segments: [
            TranscriptSegment(text: "Let's discuss the roadmap", startTime: 0, endTime: 5),
            TranscriptSegment(text: "I'll send the proposal by Friday", startTime: 5, endTime: 10),
            TranscriptSegment(text: "Sounds good, let's sync next week", startTime: 10, endTime: 15),
        ])
        meeting.transcript = VersionedArtifact(transcript)
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched2 = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched2?.state == .processing)
        #expect(fetched2?.transcript?.current.segments.count == 3)

        // 5. Add enhanced note → processed
        let enhancedNote = """
        # Quick Note

        *Discussion about roadmap and next steps.*

        ## Roadmap
        Discussed the current roadmap priorities.

        ## Action Items
        - Send proposal by Friday
        - Sync meeting next week
        """
        meeting.enhancedNote = VersionedArtifact(enhancedNote)
        meeting.state = .processed
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched3 = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched3?.state == .processed)
        #expect(fetched3?.enhancedNote?.current.contains("Roadmap") == true)
        #expect(fetched3?.enhancedNote?.version == 1)
    }

    @Test("Meeting with raw notes preserves them alongside enhanced note")
    func rawNotesPreserved() async throws {
        let service = try makeService()

        var meeting = Meeting(title: "Quick Note", source: .quickNote)
        meeting.rawNotes = "- discuss budget\n- Q3 targets\n- hiring plan"
        try await service.saveMeeting(meeting)

        // Add enhanced note
        meeting.enhancedNote = VersionedArtifact("# Enhanced version of the note")
        meeting.state = .processed
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched?.rawNotes == "- discuss budget\n- Q3 targets\n- hiring plan")
        #expect(fetched?.enhancedNote?.current == "# Enhanced version of the note")
    }

    @Test("Failed meeting preserves partial data")
    func failedMeetingPreservesData() async throws {
        let service = try makeService()

        var meeting = Meeting(title: "Quick Note", source: .quickNote)
        let transcript = Transcript(segments: [
            TranscriptSegment(text: "Hello everyone", startTime: 0, endTime: 3),
        ])
        meeting.transcript = VersionedArtifact(transcript)
        meeting.state = .failed
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched?.state == .failed)
        #expect(fetched?.transcript?.current.segments.count == 1)
        // Transcript is preserved even though enhancement failed
    }

    @Test("Recent meetings returns Quick Notes in reverse chronological order")
    func recentMeetingsOrder() async throws {
        let service = try makeService()

        for i in 1...5 {
            var meeting = Meeting(title: "Meeting \(i)", source: .quickNote)
            meeting.state = .processed
            try await service.saveMeeting(meeting)
            // Small delay to ensure different timestamps
            try await Task.sleep(nanoseconds: 10_000_000)
        }

        let recent = try await service.fetchRecentMeetings(limit: 3)
        #expect(recent.count == 3)
        #expect(recent[0].title == "Meeting 5")
        #expect(recent[1].title == "Meeting 4")
        #expect(recent[2].title == "Meeting 3")
    }

    @Test("Enhanced note version increments on re-enhancement")
    func noteVersioning() async throws {
        let service = try makeService()

        var meeting = Meeting(title: "Quick Note", source: .quickNote)
        meeting.enhancedNote = VersionedArtifact("First version")
        try await service.saveMeeting(meeting)

        let fetched1 = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched1?.enhancedNote?.version == 1)

        // Re-enhance
        meeting.enhancedNote?.update("Second version")
        meeting.updatedAt = Date()
        try await service.saveMeeting(meeting)

        let fetched2 = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched2?.enhancedNote?.version == 2)
        #expect(fetched2?.enhancedNote?.current == "Second version")
    }
}
