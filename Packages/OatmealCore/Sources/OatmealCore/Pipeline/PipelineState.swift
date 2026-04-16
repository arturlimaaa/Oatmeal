import Foundation

public struct PipelineProgress: Sendable {
    public var meetingID: UUID
    public var currentStage: String
    public var completedStages: [String]
    public var totalStages: Int
    public var error: String?

    public init(meetingID: UUID, totalStages: Int = 9) {
        self.meetingID = meetingID
        self.currentStage = ""
        self.completedStages = []
        self.totalStages = totalStages
    }

    public var fractionComplete: Double {
        guard totalStages > 0 else { return 0 }
        return Double(completedStages.count) / Double(totalStages)
    }
}

public protocol PipelineObserver: AnyObject, Sendable {
    func pipelineDidUpdateProgress(_ progress: PipelineProgress)
    func pipelineDidComplete(meetingID: UUID)
    func pipelineDidFail(meetingID: UUID, error: Error)
}
