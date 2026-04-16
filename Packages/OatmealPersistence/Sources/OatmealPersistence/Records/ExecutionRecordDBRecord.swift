import Foundation
import GRDB
import OatmealCore

struct ExecutionRecordDBRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "executionRecord"

    var id: String
    var actionCandidateID: String
    var provider: String
    var resultState: String
    var undoCapability: String
    var executedAt: Date

    init(_ record: ExecutionRecord) {
        let encoder = JSONEncoder()
        self.id = record.id.uuidString
        self.actionCandidateID = record.actionCandidateID.uuidString
        self.provider = record.provider.rawValue
        self.resultState = record.resultState.rawValue
        self.undoCapability = (try? String(data: encoder.encode(record.undoCapability), encoding: .utf8)) ?? "{}"
        self.executedAt = record.executedAt
    }

    func toModel() throws -> ExecutionRecord {
        let decoder = JSONDecoder()
        var record = ExecutionRecord(
            id: UUID(uuidString: id)!,
            actionCandidateID: UUID(uuidString: actionCandidateID)!,
            provider: ExecutionProvider(rawValue: provider) ?? .inApp,
            resultState: ExecutionResultState(rawValue: resultState) ?? .pending
        )
        record.undoCapability = (try? decoder.decode(UndoCapability.self, from: undoCapability.data(using: .utf8)!)) ?? .notSupported
        record.executedAt = executedAt
        return record
    }
}
