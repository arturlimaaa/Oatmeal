import Foundation

public struct SuggestedFact: Identifiable, Codable, Sendable {
    public let id: UUID
    public var entityType: EntityType
    public var entityID: UUID
    public var factType: String
    public var value: String
    public var evidenceSpanIDs: [UUID]
    public var reviewState: ReviewState
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        entityType: EntityType,
        entityID: UUID,
        factType: String,
        value: String
    ) {
        self.id = id
        self.entityType = entityType
        self.entityID = entityID
        self.factType = factType
        self.value = value
        self.evidenceSpanIDs = []
        self.reviewState = .pending
        self.createdAt = Date()
    }
}

public enum EntityType: String, Codable, Sendable {
    case person
    case company
    case project
}

public enum ReviewState: String, Codable, Sendable {
    case pending
    case accepted
    case rejected
}
