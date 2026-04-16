import Foundation

public protocol ActionExecutor: Sendable {
    var supportedType: String { get }
    func execute(_ action: ActionCandidate) async throws -> ExecutionRecord
    func undo(_ record: ExecutionRecord) async throws -> ExecutionRecord
}
