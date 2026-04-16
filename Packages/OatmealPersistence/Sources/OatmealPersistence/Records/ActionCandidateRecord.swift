import Foundation
import GRDB
import OatmealCore

struct ActionCandidateRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "actionCandidate"

    var id: String
    var commitmentID: String
    var meetingID: String
    var payload: String
    var confidence: String
    var approvalState: String
    var interpretation: String
    var evidenceSpanIDs: String
    var createdAt: Date
    var updatedAt: Date

    init(_ action: ActionCandidate) {
        let encoder = JSONEncoder()
        self.id = action.id.uuidString
        self.commitmentID = action.commitmentID.uuidString
        self.meetingID = action.meetingID.uuidString
        self.payload = (try? String(data: encoder.encode(action.payload), encoding: .utf8)) ?? "{}"
        self.confidence = action.confidence.rawValue
        self.approvalState = action.approvalState.rawValue
        self.interpretation = action.interpretation
        self.evidenceSpanIDs = (try? String(data: encoder.encode(action.evidenceSpanIDs), encoding: .utf8)) ?? "[]"
        self.createdAt = action.createdAt
        self.updatedAt = action.updatedAt
    }

    func toModel() throws -> ActionCandidate {
        let decoder = JSONDecoder()
        var action = ActionCandidate(
            id: UUID(uuidString: id)!,
            commitmentID: UUID(uuidString: commitmentID)!,
            meetingID: UUID(uuidString: meetingID)!,
            payload: try decoder.decode(ActionPayload.self, from: payload.data(using: .utf8)!),
            confidence: ConfidenceLevel(rawValue: confidence) ?? .needsReview,
            interpretation: interpretation
        )
        action.approvalState = ApprovalState(rawValue: approvalState) ?? .proposed
        action.evidenceSpanIDs = (try? decoder.decode([UUID].self, from: evidenceSpanIDs.data(using: .utf8)!)) ?? []
        action.createdAt = createdAt
        action.updatedAt = updatedAt
        return action
    }
}
