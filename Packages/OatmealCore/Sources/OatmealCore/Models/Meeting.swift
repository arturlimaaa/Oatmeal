import Foundation

public struct Meeting: Identifiable, Codable, Sendable {
    public let id: UUID
    public var title: String
    public var rawNotes: String
    public var enhancedNote: VersionedArtifact<String>?
    public var transcript: VersionedArtifact<Transcript>?
    public var templateID: String?
    public var attendees: [Attendee]
    public var linkedEntities: [EntityLink]
    public var state: MeetingState
    public var source: MeetingSource
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: UUID = UUID(), title: String, source: MeetingSource) {
        self.id = id
        self.title = title
        self.rawNotes = ""
        self.state = .created
        self.source = source
        self.attendees = []
        self.linkedEntities = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
