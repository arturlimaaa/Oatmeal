import Foundation
import GRDB
import OatmealCore

struct ProjectRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "project"

    var id: String
    var name: String
    var linkedPersonIDs: String
    var linkedMeetingIDs: String
    var createdAt: Date
    var updatedAt: Date

    init(_ project: Project) {
        let encoder = JSONEncoder()
        self.id = project.id.uuidString
        self.name = project.name
        self.linkedPersonIDs = (try? String(data: encoder.encode(project.linkedPersonIDs), encoding: .utf8)) ?? "[]"
        self.linkedMeetingIDs = (try? String(data: encoder.encode(project.linkedMeetingIDs), encoding: .utf8)) ?? "[]"
        self.createdAt = project.createdAt
        self.updatedAt = project.updatedAt
    }

    func toModel() throws -> Project {
        let decoder = JSONDecoder()
        var project = Project(id: UUID(uuidString: id)!, name: name)
        project.linkedPersonIDs = (try? decoder.decode([UUID].self, from: linkedPersonIDs.data(using: .utf8)!)) ?? []
        project.linkedMeetingIDs = (try? decoder.decode([UUID].self, from: linkedMeetingIDs.data(using: .utf8)!)) ?? []
        project.createdAt = createdAt
        project.updatedAt = updatedAt
        return project
    }
}
