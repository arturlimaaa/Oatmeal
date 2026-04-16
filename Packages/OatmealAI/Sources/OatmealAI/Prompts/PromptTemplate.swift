import Foundation

public protocol PromptTemplate {
    associatedtype Output: Codable & Sendable
    var version: Int { get }
    var stageName: String { get }
    func systemPrompt() -> String
    func userPrompt(context: PromptContext) -> String
    func parseResponse(_ text: String) throws -> Output
}

public struct PromptContext: Sendable {
    public var transcript: String
    public var rawNotes: String
    public var meetingTitle: String
    public var attendees: [String]
    public var templateHint: String?

    public init(
        transcript: String = "",
        rawNotes: String = "",
        meetingTitle: String = "",
        attendees: [String] = [],
        templateHint: String? = nil
    ) {
        self.transcript = transcript
        self.rawNotes = rawNotes
        self.meetingTitle = meetingTitle
        self.attendees = attendees
        self.templateHint = templateHint
    }
}

public enum PromptParseError: LocalizedError {
    case invalidJSON
    case missingRequiredField(String)

    public var errorDescription: String? {
        switch self {
        case .invalidJSON:
            return "Failed to parse LLM response as valid JSON"
        case .missingRequiredField(let field):
            return "Missing required field: \(field)"
        }
    }
}
