import Foundation
import OatmealCore

/// Transcription service using OpenAI's Whisper API.
///
/// Sends audio files to /v1/audio/transcriptions and parses the response
/// into Transcript segments. Requires an OpenAI API key (BYOK).
public final class WhisperService: TranscriptionService, @unchecked Sendable {
    public let name = "Whisper"
    private let apiKey: String
    private let model: String
    private let session: URLSession

    public init(apiKey: String, model: String = "whisper-1") {
        self.apiKey = apiKey
        self.model = model
        self.session = URLSession.shared
    }

    public func transcribe(audioURL: URL) async throws -> Transcript {
        let audioData = try Data(contentsOf: audioURL)
        let filename = audioURL.lastPathComponent

        let boundary = "Boundary-\(UUID().uuidString)"

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/audio/transcriptions")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        // Request verbose JSON for segment-level timestamps
        var body = Data()
        body.appendMultipartField(named: "model", value: model, boundary: boundary)
        body.appendMultipartField(named: "response_format", value: "verbose_json", boundary: boundary)
        body.appendMultipartField(named: "timestamp_granularities[]", value: "segment", boundary: boundary)
        body.appendMultipartFile(named: "file", filename: filename, mimeType: mimeType(for: filename), data: audioData, boundary: boundary)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (responseData, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            let responseBody = String(data: responseData, encoding: .utf8) ?? ""
            throw TranscriptionError.apiError(statusCode: statusCode, body: responseBody)
        }

        return try parseVerboseJSON(responseData)
    }

    // MARK: - Parsing

    private func parseVerboseJSON(_ data: Data) throws -> Transcript {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard let segments = json?["segments"] as? [[String: Any]] else {
            // Fallback: if no segments, use the full text as a single segment
            if let text = json?["text"] as? String {
                let duration = json?["duration"] as? Double ?? 0
                return Transcript(segments: [
                    TranscriptSegment(text: text.trimmingCharacters(in: .whitespaces), startTime: 0, endTime: duration)
                ])
            }
            throw TranscriptionError.invalidResponse
        }

        let transcriptSegments = segments.map { seg -> TranscriptSegment in
            TranscriptSegment(
                text: (seg["text"] as? String ?? "").trimmingCharacters(in: .whitespaces),
                startTime: seg["start"] as? TimeInterval ?? 0,
                endTime: seg["end"] as? TimeInterval ?? 0
            )
        }

        return Transcript(segments: transcriptSegments)
    }

    private func mimeType(for filename: String) -> String {
        let ext = (filename as NSString).pathExtension.lowercased()
        switch ext {
        case "m4a": return "audio/m4a"
        case "mp3": return "audio/mpeg"
        case "wav": return "audio/wav"
        case "webm": return "audio/webm"
        case "mp4": return "audio/mp4"
        case "ogg": return "audio/ogg"
        default: return "audio/m4a"
        }
    }
}

public enum TranscriptionError: LocalizedError {
    case apiError(statusCode: Int, body: String)
    case invalidResponse
    case noTranscriptionConfigured

    public var errorDescription: String? {
        switch self {
        case .apiError(let code, let body):
            return "Whisper API error (\(code)): \(body)"
        case .invalidResponse:
            return "Could not parse transcription response"
        case .noTranscriptionConfigured:
            return "No transcription service configured. Add an OpenAI API key in Settings."
        }
    }
}

// MARK: - Multipart Helpers

private extension Data {
    mutating func appendMultipartField(named name: String, value: String, boundary: String) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
        append("\(value)\r\n".data(using: .utf8)!)
    }

    mutating func appendMultipartFile(named name: String, filename: String, mimeType: String, data: Data, boundary: String) {
        append("--\(boundary)\r\n".data(using: .utf8)!)
        append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        append(data)
        append("\r\n".data(using: .utf8)!)
    }
}
