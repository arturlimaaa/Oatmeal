public enum MeetingState: String, Codable, Sendable {
    case created
    case recording
    case recorded
    case processing
    case processed
    case failed
}
