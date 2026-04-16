import Foundation
import GRDB
import OatmealCore

public final class GRDBService: OatmealService, @unchecked Sendable {
    private let db: DatabaseManager

    public init(database: DatabaseManager) {
        self.db = database
    }

    // MARK: - Meetings

    public func saveMeeting(_ meeting: Meeting) async throws {
        try await db.writer.write { db in
            try MeetingRecord(meeting).save(db)
        }
    }

    public func fetchMeeting(id: UUID) async throws -> Meeting? {
        try await db.reader.read { db in
            try MeetingRecord.fetchOne(db, key: id.uuidString)?.toModel()
        }
    }

    public func fetchRecentMeetings(limit: Int) async throws -> [Meeting] {
        try await db.reader.read { db in
            try MeetingRecord
                .order(Column("createdAt").desc)
                .limit(limit)
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }

    // MARK: - Commitments

    public func saveCommitment(_ commitment: Commitment) async throws {
        try await db.writer.write { db in
            try CommitmentRecord(commitment).save(db)
        }
    }

    public func fetchCommitments(forMeeting id: UUID) async throws -> [Commitment] {
        try await db.reader.read { db in
            try CommitmentRecord
                .filter(Column("meetingID") == id.uuidString)
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }

    public func fetchOpenCommitments() async throws -> [Commitment] {
        try await db.reader.read { db in
            try CommitmentRecord
                .filter(Column("status") == CommitmentStatus.open.rawValue)
                .order(Column("createdAt").desc)
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }

    // MARK: - Actions

    public func saveActionCandidate(_ action: ActionCandidate) async throws {
        try await db.writer.write { db in
            try ActionCandidateRecord(action).save(db)
        }
    }

    public func fetchActionCandidates(forMeeting id: UUID) async throws -> [ActionCandidate] {
        try await db.reader.read { db in
            try ActionCandidateRecord
                .filter(Column("meetingID") == id.uuidString)
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }

    public func fetchPendingActions() async throws -> [ActionCandidate] {
        try await db.reader.read { db in
            try ActionCandidateRecord
                .filter(Column("approvalState") == ApprovalState.proposed.rawValue ||
                        Column("approvalState") == ApprovalState.needsReview.rawValue)
                .order(Column("createdAt").desc)
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }

    // MARK: - Execution

    public func saveExecutionRecord(_ record: ExecutionRecord) async throws {
        try await db.writer.write { db in
            try ExecutionRecordDBRecord(record).save(db)
        }
    }

    // MARK: - Entities

    public func savePerson(_ person: Person) async throws {
        try await db.writer.write { db in
            try PersonRecord(person).save(db)
        }
    }

    public func saveCompany(_ company: Company) async throws {
        try await db.writer.write { db in
            try CompanyRecord(company).save(db)
        }
    }

    public func saveProject(_ project: Project) async throws {
        try await db.writer.write { db in
            try ProjectRecord(project).save(db)
        }
    }

    // MARK: - Evidence

    public func saveEvidenceSpan(_ span: EvidenceSpan) async throws {
        try await db.writer.write { db in
            try EvidenceSpanRecord(span).save(db)
        }
    }

    public func fetchEvidenceSpans(ids: [UUID]) async throws -> [EvidenceSpan] {
        try await db.reader.read { db in
            try EvidenceSpanRecord
                .filter(ids.map(\.uuidString).contains(Column("id")))
                .fetchAll(db)
                .map { try $0.toModel() }
        }
    }
}
