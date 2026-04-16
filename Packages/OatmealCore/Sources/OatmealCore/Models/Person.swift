import Foundation

public struct Person: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var email: String?
    public var linkedMeetingIDs: [UUID]
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), name: String, email: String? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.linkedMeetingIDs = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
