import Foundation

public struct Attendee: Identifiable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var email: String?
    public var personID: UUID?

    public init(id: UUID = UUID(), name: String, email: String? = nil, personID: UUID? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.personID = personID
    }
}
