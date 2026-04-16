import Foundation

public struct Commitment: Identifiable, Codable, Sendable {
    public let id: UUID
    public let meetingID: UUID
    public var text: String
    public var owner: OwnerResolution
    public var dueDate: DueDate
    public var status: CommitmentStatus
    public var confidence: ConfidenceLevel
    public var evidenceSpanIDs: [UUID]
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        meetingID: UUID,
        text: String,
        owner: OwnerResolution = .unknown,
        dueDate: DueDate = .none,
        confidence: ConfidenceLevel = .suggestion
    ) {
        self.id = id
        self.meetingID = meetingID
        self.text = text
        self.owner = owner
        self.dueDate = dueDate
        self.status = .open
        self.confidence = confidence
        self.evidenceSpanIDs = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

public enum OwnerResolution: Codable, Sendable {
    case me
    case person(id: UUID)
    case possiblePerson(id: UUID)
    case unknown
}

public enum DueDate: Codable, Sendable {
    case exact(Date)
    case approximate(String)
    case none
}

public enum CommitmentStatus: String, Codable, Sendable {
    case open
    case done
    case stale
    case rejected
}

public enum ConfidenceLevel: String, Codable, Sendable {
    case ready
    case needsReview
    case suggestion
}
