import Foundation
import GRDB
import OatmealCore

struct MeetingRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "meeting"

    var id: String
    var title: String
    var rawNotes: String
    var enhancedNote: String?
    var transcript: String?
    var templateID: String?
    var attendees: String
    var linkedEntities: String
    var state: String
    var source: String
    var createdAt: Date
    var updatedAt: Date

    init(_ meeting: Meeting) {
        let encoder = JSONEncoder()
        self.id = meeting.id.uuidString
        self.title = meeting.title
        self.rawNotes = meeting.rawNotes
        self.enhancedNote = meeting.enhancedNote.flatMap { try? String(data: encoder.encode($0), encoding: .utf8) }
        self.transcript = meeting.transcript.flatMap { try? String(data: encoder.encode($0), encoding: .utf8) }
        self.templateID = meeting.templateID
        self.attendees = (try? String(data: encoder.encode(meeting.attendees), encoding: .utf8)) ?? "[]"
        self.linkedEntities = (try? String(data: encoder.encode(meeting.linkedEntities), encoding: .utf8)) ?? "[]"
        self.state = meeting.state.rawValue
        self.source = (try? String(data: encoder.encode(meeting.source), encoding: .utf8)) ?? "{}"
        self.createdAt = meeting.createdAt
        self.updatedAt = meeting.updatedAt
    }

    func toModel() throws -> Meeting {
        let decoder = JSONDecoder()
        var meeting = Meeting(
            id: UUID(uuidString: id)!,
            title: title,
            source: try decoder.decode(MeetingSource.self, from: source.data(using: .utf8)!)
        )
        meeting.rawNotes = rawNotes
        meeting.enhancedNote = enhancedNote.flatMap { try? decoder.decode(VersionedArtifact<String>.self, from: $0.data(using: .utf8)!) }
        meeting.transcript = transcript.flatMap { try? decoder.decode(VersionedArtifact<Transcript>.self, from: $0.data(using: .utf8)!) }
        meeting.templateID = templateID
        meeting.attendees = (try? decoder.decode([Attendee].self, from: attendees.data(using: .utf8)!)) ?? []
        meeting.linkedEntities = (try? decoder.decode([EntityLink].self, from: linkedEntities.data(using: .utf8)!)) ?? []
        meeting.state = MeetingState(rawValue: state) ?? .created
        meeting.createdAt = createdAt
        meeting.updatedAt = updatedAt
        return meeting
    }
}
