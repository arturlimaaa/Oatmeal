import Foundation
import OatmealCore

public final class OpenAIProvider: LLMProvider, @unchecked Sendable {
    public let name = "OpenAI"
    private let apiKey: String
    private let model: String
    private let session: URLSession

    public var capabilities: ProviderCapabilities {
        ProviderCapabilities(
            supportsJSONMode: true,
            supportsToolUse: true,
            supportsStructuredOutput: true,
            maxContextTokens: 128_000
        )
    }

    public init(apiKey: String, model: String = "gpt-4o") {
        self.apiKey = apiKey
        self.model = model
        self.session = URLSession.shared
    }

    public func complete(_ request: CompletionRequest) async throws -> CompletionResponse {
        var urlRequest = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any] = [
            "model": model,
            "max_tokens": request.maxTokens,
            "temperature": request.temperature,
            "messages": [
                ["role": "system", "content": request.systemPrompt],
                ["role": "user", "content": request.userPrompt]
            ]
        ]

        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            throw ProviderError.apiError(statusCode: statusCode, body: String(data: data, encoding: .utf8) ?? "")
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let text = message["content"] as? String else {
            throw ProviderError.invalidResponse
        }

        let usage = json?["usage"] as? [String: Any]
        return CompletionResponse(
            text: text,
            usage: TokenUsage(
                inputTokens: usage?["prompt_tokens"] as? Int ?? 0,
                outputTokens: usage?["completion_tokens"] as? Int ?? 0
            )
        )
    }
}
