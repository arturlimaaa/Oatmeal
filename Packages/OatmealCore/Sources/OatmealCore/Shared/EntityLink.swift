import Foundation

public struct EntityLink: Codable, Sendable {
    public var entityType: EntityType
    public var entityID: UUID

    public init(entityType: EntityType, entityID: UUID) {
        self.entityType = entityType
        self.entityID = entityID
    }
}
