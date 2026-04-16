import Foundation

public struct ExecutionRecord: Identifiable, Codable, Sendable {
    public let id: UUID
    public let actionCandidateID: UUID
    public var provider: ExecutionProvider
    public var resultState: ExecutionResultState
    public var undoCapability: UndoCapability
    public var executedAt: Date

    public init(
        id: UUID = UUID(),
        actionCandidateID: UUID,
        provider: ExecutionProvider,
        resultState: ExecutionResultState = .pending
    ) {
        self.id = id
        self.actionCandidateID = actionCandidateID
        self.provider = provider
        self.resultState = resultState
        self.undoCapability = .notSupported
        self.executedAt = Date()
    }
}

public enum ExecutionProvider: String, Codable, Sendable {
    case inApp
    case googleCalendar
    case gmail
}

public enum ExecutionResultState: String, Codable, Sendable {
    case pending
    case succeeded
    case failed
    case undone
}

public enum UndoCapability: Codable, Sendable {
    case notSupported
    case supported(expiresAt: Date?)
}
