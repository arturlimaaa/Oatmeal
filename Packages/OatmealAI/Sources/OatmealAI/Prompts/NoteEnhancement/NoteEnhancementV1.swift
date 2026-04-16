import Foundation

public struct EnhancedNoteOutput: Codable, Sendable {
    public var title: String
    public var sections: [NoteSection]
    public var summary: String
}

public struct NoteSection: Codable, Sendable {
    public var heading: String
    public var content: String
    public var evidenceSegmentIndices: [Int]?
}

public struct NoteEnhancementV1: PromptTemplate {
    public typealias Output = EnhancedNoteOutput
    public let version = 1
    public let stageName = "NoteEnhancement"

    public init() {}

    public func systemPrompt() -> String {
        """
        You are a meeting note assistant. Given a transcript and optional user notes, \
        produce a clean, structured meeting note.

        Rules:
        - Preserve the user's own phrasing and emphasis when raw notes are provided
        - Organize by topic, not chronologically
        - Use clear section headings
        - Keep it concise — omit filler, small talk, and off-topic tangents
        - Do not fabricate information not present in the transcript
        - Output valid JSON matching the specified schema
        """
    }

    public func userPrompt(context: PromptContext) -> String {
        var prompt = "Meeting: \(context.meetingTitle)\n"
        if !context.attendees.isEmpty {
            prompt += "Attendees: \(context.attendees.joined(separator: ", "))\n"
        }
        prompt += "\n--- TRANSCRIPT ---\n\(context.transcript)\n"
        if !context.rawNotes.isEmpty {
            prompt += "\n--- USER NOTES ---\n\(context.rawNotes)\n"
        }
        prompt += """

        Produce a structured meeting note as JSON:
        {
          "title": "string",
          "sections": [
            {
              "heading": "string",
              "content": "string",
              "evidenceSegmentIndices": [int]
            }
          ],
          "summary": "string (2-3 sentences)"
        }
        """
        return prompt
    }

    public func parseResponse(_ text: String) throws -> EnhancedNoteOutput {
        let jsonText: String
        if let jsonStart = text.firstIndex(of: "{"),
           let jsonEnd = text.lastIndex(of: "}") {
            jsonText = String(text[jsonStart...jsonEnd])
        } else {
            jsonText = text
        }

        guard let data = jsonText.data(using: .utf8) else {
            throw PromptParseError.invalidJSON
        }

        return try JSONDecoder().decode(EnhancedNoteOutput.self, from: data)
    }
}
