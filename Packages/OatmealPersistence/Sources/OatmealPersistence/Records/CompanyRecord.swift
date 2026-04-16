import Foundation
import GRDB
import OatmealCore

struct CompanyRecord: FetchableRecord, PersistableRecord, Codable {
    static let databaseTableName = "company"

    var id: String
    var name: String
    var domain: String?
    var linkedPersonIDs: String
    var linkedMeetingIDs: String
    var createdAt: Date
    var updatedAt: Date

    init(_ company: Company) {
        let encoder = JSONEncoder()
        self.id = company.id.uuidString
        self.name = company.name
        self.domain = company.domain
        self.linkedPersonIDs = (try? String(data: encoder.encode(company.linkedPersonIDs), encoding: .utf8)) ?? "[]"
        self.linkedMeetingIDs = (try? String(data: encoder.encode(company.linkedMeetingIDs), encoding: .utf8)) ?? "[]"
        self.createdAt = company.createdAt
        self.updatedAt = company.updatedAt
    }

    func toModel() throws -> Company {
        let decoder = JSONDecoder()
        var company = Company(id: UUID(uuidString: id)!, name: name, domain: domain)
        company.linkedPersonIDs = (try? decoder.decode([UUID].self, from: linkedPersonIDs.data(using: .utf8)!)) ?? []
        company.linkedMeetingIDs = (try? decoder.decode([UUID].self, from: linkedMeetingIDs.data(using: .utf8)!)) ?? []
        company.createdAt = createdAt
        company.updatedAt = updatedAt
        return company
    }
}
