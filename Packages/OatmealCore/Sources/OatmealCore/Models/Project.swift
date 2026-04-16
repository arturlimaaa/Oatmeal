import Foundation

public struct Project: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var linkedPersonIDs: [UUID]
    public var linkedMeetingIDs: [UUID]
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
        self.linkedPersonIDs = []
        self.linkedMeetingIDs = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
