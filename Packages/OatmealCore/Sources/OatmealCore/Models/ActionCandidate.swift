import Foundation

public struct ActionCandidate: Identifiable, Codable, Sendable {
    public let id: UUID
    public let commitmentID: UUID
    public let meetingID: UUID
    public var payload: ActionPayload
    public var confidence: ConfidenceLevel
    public var approvalState: ApprovalState
    public var interpretation: String
    public var evidenceSpanIDs: [UUID]
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        commitmentID: UUID,
        meetingID: UUID,
        payload: ActionPayload,
        confidence: ConfidenceLevel = .needsReview,
        interpretation: String = ""
    ) {
        self.id = id
        self.commitmentID = commitmentID
        self.meetingID = meetingID
        self.payload = payload
        self.confidence = confidence
        self.approvalState = .proposed
        self.interpretation = interpretation
        self.evidenceSpanIDs = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

public enum ApprovalState: String, Codable, Sendable {
    case proposed
    case needsReview
    case approved
    case rejected
}

public enum ActionPayload: Codable, Sendable {
    case personalReminder(PersonalReminderPayload)
    case calendarBlock(CalendarBlockPayload)
    case draftEmail(DraftEmailPayload)
    case inAppTask(InAppTaskPayload)
    case meetingFollowUp(MeetingFollowUpPayload)
}

public struct PersonalReminderPayload: Codable, Sendable {
    public var title: String
    public var remindAt: Date?
    public var notes: String

    public init(title: String, remindAt: Date? = nil, notes: String = "") {
        self.title = title
        self.remindAt = remindAt
        self.notes = notes
    }
}

public struct CalendarBlockPayload: Codable, Sendable {
    public var title: String
    public var startTime: Date?
    public var endTime: Date?
    public var notes: String

    public init(title: String, startTime: Date? = nil, endTime: Date? = nil, notes: String = "") {
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
        self.notes = notes
    }
}

public struct DraftEmailPayload: Codable, Sendable {
    public var recipients: [String]
    public var subject: String
    public var body: String

    public init(recipients: [String] = [], subject: String = "", body: String = "") {
        self.recipients = recipients
        self.subject = subject
        self.body = body
    }
}

public struct InAppTaskPayload: Codable, Sendable {
    public var title: String
    public var dueDate: Date?
    public var notes: String

    public init(title: String, dueDate: Date? = nil, notes: String = "") {
        self.title = title
        self.dueDate = dueDate
        self.notes = notes
    }
}

public struct MeetingFollowUpPayload: Codable, Sendable {
    public var proposedTitle: String
    public var proposedAttendees: [String]
    public var proposedDuration: TimeInterval?
    public var notes: String

    public init(proposedTitle: String = "", proposedAttendees: [String] = [], proposedDuration: TimeInterval? = nil, notes: String = "") {
        self.proposedTitle = proposedTitle
        self.proposedAttendees = proposedAttendees
        self.proposedDuration = proposedDuration
        self.notes = notes
    }
}
