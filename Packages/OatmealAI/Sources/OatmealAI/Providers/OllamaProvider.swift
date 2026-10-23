import Foundation
import OatmealCore

public final class OllamaProvider: LLMProvider, @unchecked Sendable {
    public let name: String
    private let model: String
    private let session: URLSession

    private static let baseURL = "http://localhost:11434"

    public var capabilities: ProviderCapabilities {
        ProviderCapabilities(
            supportsJSONMode: false,
            supportsToolUse: false,
            supportsStructuredOutput: false,
            maxContextTokens: 8192
        )
    }

    public init(model: String) {
        self.model = model
        self.name = "Ollama (\(model))"
        self.session = URLSession.shared
    }

    public func complete(_ request: CompletionRequest) async throws -> CompletionResponse {
        var urlRequest = URLRequest(url: URL(string: "\(Self.baseURL)/v1/chat/completions")!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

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

    // MARK: - Discovery

    /// Returns true if Ollama is running and reachable.
    public static func isAvailable() async -> Bool {
        do {
            _ = try await discoverModels()
            return true
        } catch {
            return false
        }
    }

    /// Discovers available models from the local Ollama server.
    /// Returns an array of model name strings.
    public static func discoverModels() async throws -> [String] {
        let url = URL(string: "\(baseURL)/api/tags")!
        let session = URLSession.shared

        var request = URLRequest(url: url)
        request.timeoutInterval = 3

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ProviderError.apiError(
                statusCode: (response as? HTTPURLResponse)?.statusCode ?? 0,
                body: String(data: data, encoding: .utf8) ?? ""
            )
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let models = json?["models"] as? [[String: Any]] else {
            throw ProviderError.invalidResponse
        }

        return models.compactMap { $0["name"] as? String }
    }
}
