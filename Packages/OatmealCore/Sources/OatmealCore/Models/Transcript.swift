import Foundation

public struct Transcript: Codable, Sendable {
    public var segments: [TranscriptSegment]

    public init(segments: [TranscriptSegment] = []) {
        self.segments = segments
    }
}

public struct TranscriptSegment: Identifiable, Codable, Sendable {
    public let id: UUID
    public var speakerLabel: String?
    public var speakerID: UUID?
    public var text: String
    public var startTime: TimeInterval
    public var endTime: TimeInterval

    public init(id: UUID = UUID(), text: String, startTime: TimeInterval, endTime: TimeInterval) {
        self.id = id
        self.text = text
        self.startTime = startTime
        self.endTime = endTime
    }
}
