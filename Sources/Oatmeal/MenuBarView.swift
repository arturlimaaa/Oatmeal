import SwiftUI
import OatmealUI
import OatmealCore
import OatmealCapture

struct MenuBarView: View {
    let appState: AppState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: OatmealSpacing.sm) {
            if appState.coordinator.isRecording {
                RecordingIndicator(duration: appState.coordinator.recordingDuration)
                    .padding(.horizontal, OatmealSpacing.md)

                Divider()

                Button("Stop Recording") {
                    Task { await appState.coordinator.stopRecording() }
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
            } else {
                if appState.coordinator.pipeline.isProcessing {
                    HStack(spacing: OatmealSpacing.sm) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Processing...")
                            .font(OatmealTypography.body)
                    }
                    .padding(.horizontal, OatmealSpacing.md)

                    Divider()
                }

                Button("Start Quick Note") {
                    Task {
                        await appState.coordinator.startQuickNote()
                        openWindow(id: "main")
                        NSApp.activate(ignoringOtherApps: true)
                    }
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
            }

            Divider()

            Button("Open Oatmeal") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }

            Divider()

            SettingsLink {
                Text("Settings...")
            }
            .keyboardShortcut(",")

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .padding(.vertical, OatmealSpacing.sm)
    }
}
