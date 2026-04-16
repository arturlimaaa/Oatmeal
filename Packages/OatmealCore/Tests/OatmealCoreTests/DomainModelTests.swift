import Testing
import Foundation
@testable import OatmealCore

@Suite("Domain Model Tests")
struct DomainModelTests {

    @Test("Meeting initializes with correct defaults")
    func meetingDefaults() {
        let meeting = Meeting(title: "Standup", source: .quickNote)
        #expect(meeting.title == "Standup")
        #expect(meeting.rawNotes == "")
        #expect(meeting.state == .created)
        #expect(meeting.attendees.isEmpty)
        #expect(meeting.linkedEntities.isEmpty)
        #expect(meeting.enhancedNote == nil)
        #expect(meeting.transcript == nil)
    }

    @Test("Meeting is Codable round-trip")
    func meetingCodable() throws {
        let meeting = Meeting(title: "Demo", source: .quickNote)
        let data = try JSONEncoder().encode(meeting)
        let decoded = try JSONDecoder().decode(Meeting.self, from: data)
        #expect(decoded.id == meeting.id)
        #expect(decoded.title == meeting.title)
        #expect(decoded.state == meeting.state)
    }

    @Test("Commitment supports ambiguous ownership")
    func commitmentOwnership() {
        let personID = UUID()
        let commitment = Commitment(
            meetingID: UUID(),
            text: "Send the report",
            owner: .possiblePerson(id: personID),
            dueDate: .approximate("next week"),
            confidence: .needsReview
        )
        #expect(commitment.status == .open)
        if case .possiblePerson(let id) = commitment.owner {
            #expect(id == personID)
        } else {
            Issue.record("Expected possiblePerson owner")
        }
        if case .approximate(let text) = commitment.dueDate {
            #expect(text == "next week")
        } else {
            Issue.record("Expected approximate due date")
        }
    }

    @Test("Commitment is Codable round-trip")
    func commitmentCodable() throws {
        let commitment = Commitment(
            meetingID: UUID(),
            text: "Follow up with Alex",
            owner: .me,
            dueDate: .exact(Date()),
            confidence: .ready
        )
        let data = try JSONEncoder().encode(commitment)
        let decoded = try JSONDecoder().decode(Commitment.self, from: data)
        #expect(decoded.id == commitment.id)
        #expect(decoded.text == commitment.text)
    }

    @Test("All five action payload types encode/decode")
    func actionPayloadsCodable() throws {
        let payloads: [ActionPayload] = [
            .personalReminder(PersonalReminderPayload(title: "Call back")),
            .calendarBlock(CalendarBlockPayload(title: "Focus time")),
            .draftEmail(DraftEmailPayload(recipients: ["a@b.com"], subject: "Follow-up", body: "Hi")),
            .inAppTask(InAppTaskPayload(title: "Review deck")),
            .meetingFollowUp(MeetingFollowUpPayload(proposedTitle: "Sync"))
        ]
        for payload in payloads {
            let action = ActionCandidate(
                commitmentID: UUID(),
                meetingID: UUID(),
                payload: payload
            )
            let data = try JSONEncoder().encode(action)
            let decoded = try JSONDecoder().decode(ActionCandidate.self, from: data)
            #expect(decoded.id == action.id)
        }
    }

    @Test("VersionedArtifact increments version on update")
    func versionedArtifact() {
        var artifact = VersionedArtifact("first")
        #expect(artifact.version == 1)
        #expect(artifact.current == "first")

        artifact.update("second")
        #expect(artifact.version == 2)
        #expect(artifact.current == "second")

        artifact.update("third")
        #expect(artifact.version == 3)
    }

    @Test("MeetingState covers all lifecycle phases")
    func meetingStates() {
        let states: [MeetingState] = [.created, .recording, .recorded, .processing, .processed, .failed]
        #expect(states.count == 6)
        for state in states {
            let data = try! JSONEncoder().encode(state)
            let decoded = try! JSONDecoder().decode(MeetingState.self, from: data)
            #expect(decoded == state)
        }
    }
}
