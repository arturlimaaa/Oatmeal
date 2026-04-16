import Foundation
import GRDB
import OatmealCore

struct PersonRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "person"

    var id: String
    var name: String
    var email: String?
    var linkedMeetingIDs: String
    var createdAt: Date
    var updatedAt: Date

    init(_ person: Person) {
        let encoder = JSONEncoder()
        self.id = person.id.uuidString
        self.name = person.name
        self.email = person.email
        self.linkedMeetingIDs = (try? String(data: encoder.encode(person.linkedMeetingIDs), encoding: .utf8)) ?? "[]"
        self.createdAt = person.createdAt
        self.updatedAt = person.updatedAt
    }

    func toModel() throws -> Person {
        let decoder = JSONDecoder()
        var person = Person(id: UUID(uuidString: id)!, name: name, email: email)
        person.linkedMeetingIDs = (try? decoder.decode([UUID].self, from: linkedMeetingIDs.data(using: .utf8)!)) ?? []
        person.createdAt = createdAt
        person.updatedAt = updatedAt
        return person
    }
}
