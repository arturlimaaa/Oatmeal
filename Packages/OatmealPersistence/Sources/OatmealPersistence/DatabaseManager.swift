import Foundation
import GRDB
import OatmealCore

public final class DatabaseManager: @unchecked Sendable {
    private let dbWriter: any DatabaseWriter

    public static func create(at path: String? = nil) throws -> DatabaseManager {
        let dbPath = path ?? Self.defaultDatabasePath()

        let directory = (dbPath as NSString).deletingLastPathComponent
        try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)

        let dbPool = try DatabasePool(path: dbPath)
        let manager = DatabaseManager(dbWriter: dbPool)
        try manager.migrate()
        return manager
    }

    /// In-memory database for testing.
    public static func inMemory() throws -> DatabaseManager {
        let dbQueue = try DatabaseQueue()
        let manager = DatabaseManager(dbWriter: dbQueue)
        try manager.migrate()
        return manager
    }

    private init(dbWriter: any DatabaseWriter) {
        self.dbWriter = dbWriter
    }

    public static func defaultDatabasePath() -> String {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let oatmealDir = appSupport.appendingPathComponent("Oatmeal")
        return oatmealDir.appendingPathComponent("oatmeal.db").path
    }

    // MARK: - Migrations

    private func migrate() throws {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1_initial") { db in
            try db.create(table: "meeting") { t in
                t.primaryKey("id", .text).notNull()
                t.column("title", .text).notNull()
                t.column("rawNotes", .text).notNull().defaults(to: "")
                t.column("enhancedNote", .text)
                t.column("transcript", .text)
                t.column("templateID", .text)
                t.column("attendees", .text).notNull().defaults(to: "[]")
                t.column("linkedEntities", .text).notNull().defaults(to: "[]")
                t.column("state", .text).notNull()
                t.column("source", .text).notNull()
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "evidenceSpan") { t in
                t.primaryKey("id", .text).notNull()
                t.column("meetingID", .text).notNull().references("meeting", onDelete: .cascade)
                t.column("segmentIDs", .text).notNull()
                t.column("summary", .text).notNull()
            }

            try db.create(table: "commitment") { t in
                t.primaryKey("id", .text).notNull()
                t.column("meetingID", .text).notNull().references("meeting", onDelete: .cascade)
                t.column("text", .text).notNull()
                t.column("owner", .text).notNull()
                t.column("dueDate", .text).notNull()
                t.column("status", .text).notNull()
                t.column("confidence", .text).notNull()
                t.column("evidenceSpanIDs", .text).notNull().defaults(to: "[]")
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "actionCandidate") { t in
                t.primaryKey("id", .text).notNull()
                t.column("commitmentID", .text).notNull().references("commitment", onDelete: .cascade)
                t.column("meetingID", .text).notNull().references("meeting", onDelete: .cascade)
                t.column("payload", .text).notNull()
                t.column("confidence", .text).notNull()
                t.column("approvalState", .text).notNull()
                t.column("interpretation", .text).notNull()
                t.column("evidenceSpanIDs", .text).notNull().defaults(to: "[]")
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "executionRecord") { t in
                t.primaryKey("id", .text).notNull()
                t.column("actionCandidateID", .text).notNull().references("actionCandidate", onDelete: .cascade)
                t.column("provider", .text).notNull()
                t.column("resultState", .text).notNull()
                t.column("undoCapability", .text).notNull()
                t.column("executedAt", .datetime).notNull()
            }

            try db.create(table: "person") { t in
                t.primaryKey("id", .text).notNull()
                t.column("name", .text).notNull()
                t.column("email", .text)
                t.column("linkedMeetingIDs", .text).notNull().defaults(to: "[]")
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "company") { t in
                t.primaryKey("id", .text).notNull()
                t.column("name", .text).notNull()
                t.column("domain", .text)
                t.column("linkedPersonIDs", .text).notNull().defaults(to: "[]")
                t.column("linkedMeetingIDs", .text).notNull().defaults(to: "[]")
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "project") { t in
                t.primaryKey("id", .text).notNull()
                t.column("name", .text).notNull()
                t.column("linkedPersonIDs", .text).notNull().defaults(to: "[]")
                t.column("linkedMeetingIDs", .text).notNull().defaults(to: "[]")
                t.column("createdAt", .datetime).notNull()
                t.column("updatedAt", .datetime).notNull()
            }

            try db.create(table: "suggestedFact") { t in
                t.primaryKey("id", .text).notNull()
                t.column("entityType", .text).notNull()
                t.column("entityID", .text).notNull()
                t.column("factType", .text).notNull()
                t.column("value", .text).notNull()
                t.column("evidenceSpanIDs", .text).notNull().defaults(to: "[]")
                t.column("reviewState", .text).notNull()
                t.column("createdAt", .datetime).notNull()
            }

            // Indexes
            try db.create(index: "commitment_meetingID", on: "commitment", columns: ["meetingID"])
            try db.create(index: "commitment_status", on: "commitment", columns: ["status"])
            try db.create(index: "actionCandidate_meetingID", on: "actionCandidate", columns: ["meetingID"])
            try db.create(index: "actionCandidate_approvalState", on: "actionCandidate", columns: ["approvalState"])
            try db.create(index: "evidenceSpan_meetingID", on: "evidenceSpan", columns: ["meetingID"])
        }

        try migrator.migrate(dbWriter)
    }

    // MARK: - Database Access

    public var reader: any DatabaseReader { dbWriter }
    public var writer: any DatabaseWriter { dbWriter }
}
