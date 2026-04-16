import Testing
import Foundation
@testable import OatmealPersistence
@testable import OatmealCore

@Suite("Database Manager Tests")
struct DatabaseManagerTests {

    @Test("Migrations run successfully on in-memory database")
    func migrationsRun() throws {
        let db = try DatabaseManager.inMemory()
        // If we get here without throwing, migrations succeeded
        _ = db.reader
    }

    @Test("Meeting round-trip through database")
    func meetingRoundTrip() async throws {
        let db = try DatabaseManager.inMemory()
        let service = GRDBService(database: db)

        let meeting = Meeting(title: "Test Standup", source: .quickNote)
        try await service.saveMeeting(meeting)

        let fetched = try await service.fetchMeeting(id: meeting.id)
        #expect(fetched != nil)
        #expect(fetched?.title == "Test Standup")
        #expect(fetched?.state == .created)
    }

    @Test("Commitment round-trip through database")
    func commitmentRoundTrip() async throws {
        let db = try DatabaseManager.inMemory()
        let service = GRDBService(database: db)

        let meeting = Meeting(title: "Planning", source: .quickNote)
        try await service.saveMeeting(meeting)

        let commitment = Commitment(
            meetingID: meeting.id,
            text: "Send the report by Friday",
            owner: .me,
            dueDate: .approximate("Friday"),
            confidence: .ready
        )
        try await service.saveCommitment(commitment)

        let fetched = try await service.fetchCommitments(forMeeting: meeting.id)
        #expect(fetched.count == 1)
        #expect(fetched[0].text == "Send the report by Friday")
        if case .me = fetched[0].owner {} else {
            Issue.record("Expected .me owner")
        }
    }

    @Test("fetchOpenCommitments returns only open commitments")
    func openCommitments() async throws {
        let db = try DatabaseManager.inMemory()
        let service = GRDBService(database: db)

        let meeting = Meeting(title: "Sync", source: .quickNote)
        try await service.saveMeeting(meeting)

        let open = Commitment(meetingID: meeting.id, text: "Open item", confidence: .ready)
        var done = Commitment(meetingID: meeting.id, text: "Done item", confidence: .ready)
        done.status = .done

        try await service.saveCommitment(open)
        try await service.saveCommitment(done)

        let results = try await service.fetchOpenCommitments()
        #expect(results.count == 1)
        #expect(results[0].text == "Open item")
    }

    @Test("fetchRecentMeetings respects limit")
    func recentMeetingsLimit() async throws {
        let db = try DatabaseManager.inMemory()
        let service = GRDBService(database: db)

        for i in 0..<5 {
            let meeting = Meeting(title: "Meeting \(i)", source: .quickNote)
            try await service.saveMeeting(meeting)
        }

        let results = try await service.fetchRecentMeetings(limit: 3)
        #expect(results.count == 3)
    }
}
