import Foundation

public protocol TranscriptionService: Sendable {
    var name: String { get }
    func transcribe(audioURL: URL) async throws -> Transcript
}
