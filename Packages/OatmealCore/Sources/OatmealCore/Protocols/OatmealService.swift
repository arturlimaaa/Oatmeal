import Foundation

public protocol OatmealService: Sendable {
    // Meetings
    func saveMeeting(_ meeting: Meeting) async throws
    func fetchMeeting(id: UUID) async throws -> Meeting?
    func fetchRecentMeetings(limit: Int) async throws -> [Meeting]

    // Commitments
    func saveCommitment(_ commitment: Commitment) async throws
    func fetchCommitments(forMeeting id: UUID) async throws -> [Commitment]
    func fetchOpenCommitments() async throws -> [Commitment]

    // Actions
    func saveActionCandidate(_ action: ActionCandidate) async throws
    func fetchActionCandidates(forMeeting id: UUID) async throws -> [ActionCandidate]
    func fetchPendingActions() async throws -> [ActionCandidate]

    // Execution
    func saveExecutionRecord(_ record: ExecutionRecord) async throws

    // Entities
    func savePerson(_ person: Person) async throws
    func saveCompany(_ company: Company) async throws
    func saveProject(_ project: Project) async throws

    // Evidence
    func saveEvidenceSpan(_ span: EvidenceSpan) async throws
    func fetchEvidenceSpans(ids: [UUID]) async throws -> [EvidenceSpan]
}
