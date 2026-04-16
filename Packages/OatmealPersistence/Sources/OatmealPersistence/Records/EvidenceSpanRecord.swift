import Foundation
import GRDB
import OatmealCore

struct EvidenceSpanRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "evidenceSpan"

    var id: String
    var meetingID: String
    var segmentIDs: String
    var summary: String

    init(_ span: EvidenceSpan) {
        let encoder = JSONEncoder()
        self.id = span.id.uuidString
        self.meetingID = span.meetingID.uuidString
        self.segmentIDs = (try? String(data: encoder.encode(span.segmentIDs), encoding: .utf8)) ?? "[]"
        self.summary = span.summary
    }

    func toModel() throws -> EvidenceSpan {
        let decoder = JSONDecoder()
        return EvidenceSpan(
            id: UUID(uuidString: id)!,
            meetingID: UUID(uuidString: meetingID)!,
            segmentIDs: (try? decoder.decode([UUID].self, from: segmentIDs.data(using: .utf8)!)) ?? [],
            summary: summary
        )
    }
}
