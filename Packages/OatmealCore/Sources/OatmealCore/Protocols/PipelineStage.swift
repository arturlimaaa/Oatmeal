public protocol PipelineStage: Sendable {
    associatedtype Input: Sendable
    associatedtype Output: Sendable
    var name: String { get }
    func process(_ input: Input) async throws -> Output
}
