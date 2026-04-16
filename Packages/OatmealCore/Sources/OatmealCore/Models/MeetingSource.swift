public enum MeetingSource: Codable, Sendable {
    case quickNote
    case calendar(calendarEventID: String)
    case detected(app: DetectedApp)
}

public enum DetectedApp: String, Codable, Sendable {
    case googleMeet
    case zoom
    case teams
}
