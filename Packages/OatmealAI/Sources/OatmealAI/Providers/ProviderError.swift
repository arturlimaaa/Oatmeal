import Foundation

public enum ProviderError: LocalizedError {
    case apiError(statusCode: Int, body: String)
    case invalidResponse
    case noProviderConfigured

    public var errorDescription: String? {
        switch self {
        case .apiError(let statusCode, let body):
            return "API error (\(statusCode)): \(body)"
        case .invalidResponse:
            return "Invalid response from provider"
        case .noProviderConfigured:
            return "No AI provider configured. Add an API key in Settings to enable enhanced features."
        }
    }
}
