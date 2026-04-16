import Foundation

public struct CompletionRequest: Sendable {
    public var systemPrompt: String
    public var userPrompt: String
    public var maxTokens: Int
    public var temperature: Double

    public init(systemPrompt: String, userPrompt: String, maxTokens: Int = 4096, temperature: Double = 0.3) {
        self.systemPrompt = systemPrompt
        self.userPrompt = userPrompt
        self.maxTokens = maxTokens
        self.temperature = temperature
    }
}

public struct CompletionResponse: Sendable {
    public var text: String
    public var usage: TokenUsage?

    public init(text: String, usage: TokenUsage? = nil) {
        self.text = text
        self.usage = usage
    }
}

public struct TokenUsage: Sendable {
    public var inputTokens: Int
    public var outputTokens: Int

    public init(inputTokens: Int, outputTokens: Int) {
        self.inputTokens = inputTokens
        self.outputTokens = outputTokens
    }
}

public struct ProviderCapabilities: Sendable {
    public var supportsJSONMode: Bool
    public var supportsToolUse: Bool
    public var supportsStructuredOutput: Bool
    public var maxContextTokens: Int

    public init(supportsJSONMode: Bool = false, supportsToolUse: Bool = false, supportsStructuredOutput: Bool = false, maxContextTokens: Int = 4096) {
        self.supportsJSONMode = supportsJSONMode
        self.supportsToolUse = supportsToolUse
        self.supportsStructuredOutput = supportsStructuredOutput
        self.maxContextTokens = maxContextTokens
    }
}

public protocol LLMProvider: Sendable {
    var name: String { get }
    var capabilities: ProviderCapabilities { get }
    func complete(_ request: CompletionRequest) async throws -> CompletionResponse
}
