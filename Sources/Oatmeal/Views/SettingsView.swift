import SwiftUI
import OatmealUI

/// Settings view for configuring API keys (BYOK).
///
/// Users enter their own OpenAI and/or Anthropic keys. Keys are stored
/// in the macOS Keychain. At minimum, an OpenAI key is needed for
/// transcription (Whisper) and note enhancement.
struct SettingsView: View {
    @State private var openAIKey: String = ""
    @State private var anthropicKey: String = ""
    @State private var openAISaved = false
    @State private var anthropicSaved = false

    private let keyStore = APIKeyStore.shared

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: OatmealSpacing.xs) {
                    Text("Oatmeal uses your own API keys to transcribe and enhance meeting notes. Keys are stored securely in your macOS Keychain and never leave your machine.")
                        .font(OatmealTypography.caption)
                        .foregroundStyle(OatmealColors.textSecondary)
                }
            }

            Section("OpenAI (required for transcription)") {
                HStack {
                    SecureField("sk-...", text: $openAIKey)
                        .textFieldStyle(.roundedBorder)

                    if openAISaved {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }

                    Button("Save") {
                        saveKey(.openAI, value: openAIKey)
                        openAISaved = true
                    }
                    .disabled(openAIKey.isEmpty)
                }

                if keyStore.hasKey(for: .openAI) && openAIKey.isEmpty {
                    HStack(spacing: OatmealSpacing.xs) {
                        Image(systemName: "key.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                        Text("Key configured")
                            .font(OatmealTypography.caption)
                            .foregroundStyle(OatmealColors.textSecondary)
                        Spacer()
                        Button("Remove", role: .destructive) {
                            keyStore.delete(for: .openAI)
                            openAISaved = false
                        }
                        .font(OatmealTypography.caption)
                    }
                }
            }

            Section("Anthropic (optional, for note enhancement)") {
                HStack {
                    SecureField("sk-ant-...", text: $anthropicKey)
                        .textFieldStyle(.roundedBorder)

                    if anthropicSaved {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }

                    Button("Save") {
                        saveKey(.anthropic, value: anthropicKey)
                        anthropicSaved = true
                    }
                    .disabled(anthropicKey.isEmpty)
                }

                if keyStore.hasKey(for: .anthropic) && anthropicKey.isEmpty {
                    HStack(spacing: OatmealSpacing.xs) {
                        Image(systemName: "key.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                        Text("Key configured")
                            .font(OatmealTypography.caption)
                            .foregroundStyle(OatmealColors.textSecondary)
                        Spacer()
                        Button("Remove", role: .destructive) {
                            keyStore.delete(for: .anthropic)
                            anthropicSaved = false
                        }
                        .font(OatmealTypography.caption)
                    }
                }
            }

            Section("How it works") {
                VStack(alignment: .leading, spacing: OatmealSpacing.sm) {
                    infoRow(icon: "waveform", text: "Audio is transcribed using OpenAI Whisper")
                    infoRow(icon: "doc.text", text: "Notes are enhanced using your preferred LLM")
                    infoRow(icon: "lock.shield", text: "All data stays on your Mac — nothing is stored remotely")
                    infoRow(icon: "key", text: "API calls go directly from your machine to the provider")
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 500)
    }

    private func saveKey(_ service: APIKeyStore.Service, value: String) {
        try? keyStore.save(key: value, for: service)
    }

    private func infoRow(icon: String, text: String) -> some View {
        HStack(spacing: OatmealSpacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(OatmealColors.textSecondary)
                .frame(width: 20)
            Text(text)
                .font(OatmealTypography.caption)
        }
    }
}
