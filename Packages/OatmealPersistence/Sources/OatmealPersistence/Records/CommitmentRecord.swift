import Foundation
import GRDB
import OatmealCore

struct CommitmentRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "commitment"

    var id: String
    var meetingID: String
    var text: String
    var owner: String
    var dueDate: String
    var status: String
    var confidence: String
    var evidenceSpanIDs: String
    var createdAt: Date
    var updatedAt: Date

    init(_ commitment: Commitment) {
        let encoder = JSONEncoder()
        self.id = commitment.id.uuidString
        self.meetingID = commitment.meetingID.uuidString
        self.text = commitment.text
        self.owner = (try? String(data: encoder.encode(commitment.owner), encoding: .utf8)) ?? "{}"
        self.dueDate = (try? String(data: encoder.encode(commitment.dueDate), encoding: .utf8)) ?? "{}"
        self.status = commitment.status.rawValue
        self.confidence = commitment.confidence.rawValue
        self.evidenceSpanIDs = (try? String(data: encoder.encode(commitment.evidenceSpanIDs), encoding: .utf8)) ?? "[]"
        self.createdAt = commitment.createdAt
        self.updatedAt = commitment.updatedAt
    }

    func toModel() throws -> Commitment {
        let decoder = JSONDecoder()
        var commitment = Commitment(
            id: UUID(uuidString: id)!,
            meetingID: UUID(uuidString: meetingID)!,
            text: text,
            owner: try decoder.decode(OwnerResolution.self, from: owner.data(using: .utf8)!),
            dueDate: try decoder.decode(DueDate.self, from: dueDate.data(using: .utf8)!),
            confidence: ConfidenceLevel(rawValue: confidence) ?? .suggestion
        )
        commitment.status = CommitmentStatus(rawValue: status) ?? .open
        commitment.evidenceSpanIDs = (try? decoder.decode([UUID].self, from: evidenceSpanIDs.data(using: .utf8)!)) ?? []
        commitment.createdAt = createdAt
        commitment.updatedAt = updatedAt
        return commitment
    }
}
