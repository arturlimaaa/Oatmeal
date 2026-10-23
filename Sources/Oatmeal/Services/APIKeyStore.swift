import Foundation
import Security

/// Securely stores API keys in the macOS Keychain.
///
/// Supports OpenAI and Anthropic keys for BYOK configuration.
/// Keys are stored per-service with the "com.oatmeal" prefix.
final class APIKeyStore {
    static let shared = APIKeyStore()

    enum Service: String, CaseIterable {
        case openAI = "com.oatmeal.openai-key"
        case anthropic = "com.oatmeal.anthropic-key"
        case gemini = "com.oatmeal.gemini-key"

        var displayName: String {
            switch self {
            case .openAI: return "OpenAI"
            case .anthropic: return "Anthropic"
            case .gemini: return "Gemini"
            }
        }

        var placeholder: String {
            switch self {
            case .openAI: return "sk-..."
            case .anthropic: return "sk-ant-..."
            case .gemini: return "AI..."
            }
        }
    }

    private init() {}

    /// Saves an API key for the given service.
    func save(key: String, for service: Service) throws {
        let data = Data(key.utf8)

        // Delete any existing key first
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service.rawValue,
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service.rawValue,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.saveFailed(status)
        }
    }

    /// Loads the API key for the given service, or nil if not set.
    func load(for service: Service) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    /// Deletes the API key for the given service.
    func delete(for service: Service) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service.rawValue,
        ]
        SecItemDelete(query as CFDictionary)
    }

    /// Returns true if the given service has a key configured.
    func hasKey(for service: Service) -> Bool {
        load(for: service) != nil
    }
}

enum KeychainError: LocalizedError {
    case saveFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .saveFailed(let status):
            return "Failed to save to Keychain (status: \(status))"
        }
    }
}
