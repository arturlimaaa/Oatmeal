import Foundation

public struct EvidenceSpan: Identifiable, Codable, Sendable {
    public let id: UUID
    public let meetingID: UUID
    public let segmentIDs: [UUID]
    public var summary: String

    public init(id: UUID = UUID(), meetingID: UUID, segmentIDs: [UUID], summary: String) {
        self.id = id
        self.meetingID = meetingID
        self.segmentIDs = segmentIDs
        self.summary = summary
    }
}
