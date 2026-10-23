import SwiftUI
import OatmealCore
import OatmealUI
import OatmealAI
import OatmealPersistence
import OatmealCapture

@main
struct OatmealApp: App {
    @State private var appState: AppState

    init() {
        let state = AppState()
        _appState = State(initialValue: state)
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(appState: appState)
        } label: {
            Label("Oatmeal", systemImage: appState.coordinator.isRecording ? "record.circle.fill" : "circle.dotted")
                .symbolRenderingMode(.palette)
                .foregroundStyle(appState.coordinator.isRecording ? .red : .primary)
        }

        Window("Oatmeal", id: "main") {
            ContentView(appState: appState)
                .frame(minWidth: 700, minHeight: 500)
                .task { await appState.loadMeetings() }
        }
        .defaultSize(width: 900, height: 650)

        Settings {
            SettingsView()
        }
    }
}

/// Central app state that owns all services and coordinates the UI.
@Observable
final class AppState {
    // Services
    let service: OatmealService
    let coordinator: QuickNoteCoordinator
    private let db: DatabaseManager

    // UI state
    var recentMeetings: [Meeting] = []
    var selectedMeetingID: UUID?

    var selectedMeeting: Meeting? {
        if let id = selectedMeetingID {
            return recentMeetings.first { $0.id == id }
        }
        return nil
    }

    init() {
        // Initialize persistence
        let database: DatabaseManager
        do {
            database = try DatabaseManager.create()
        } catch {
            fatalError("Failed to create database: \(error)")
        }
        self.db = database

        let grdbService = GRDBService(database: database)
        self.service = grdbService

        // Build AI providers from stored keys
        let keyStore = APIKeyStore.shared
        let transcriptionService: TranscriptionService? = keyStore.load(for: .openAI).map {
            WhisperService(apiKey: $0)
        }
        let llmProvider: LLMProvider? = {
            // Prefer Anthropic for note enhancement, fall back to OpenAI
            if let key = keyStore.load(for: .anthropic) {
                return AnthropicProvider(apiKey: key)
            }
            if let key = keyStore.load(for: .openAI) {
                return OpenAIProvider(apiKey: key)
            }
            return nil
        }()

        let pipeline = MeetingPipeline(
            service: grdbService,
            transcriptionService: transcriptionService,
            llmProvider: llmProvider
        )

        let coordinator = QuickNoteCoordinator(service: grdbService, pipeline: pipeline)
        self.coordinator = coordinator

        coordinator.onRecordingProcessed = { [weak self] in
            await self?.refreshAfterRecording()
        }
    }

    func loadMeetings() async {
        do {
            var meetings = try await service.fetchRecentMeetings(limit: 50)

            // Clean up stale meetings stuck in transient states from previous sessions.
            // If the coordinator isn't actively recording, these can never complete.
            if !coordinator.isRecording {
                for i in meetings.indices {
                    let state = meetings[i].state
                    if state == .recording || state == .recorded || state == .processing {
                        meetings[i].state = .failed
                        meetings[i].updatedAt = Date()
                        try? await service.saveMeeting(meetings[i])
                    }
                }
            }

            recentMeetings = meetings
        } catch {
            // Silently fail on load — empty state will show
        }
    }

    func refreshAfterRecording() async {
        await loadMeetings()
        // Select the just-recorded meeting
        if let meeting = coordinator.currentMeeting {
            selectedMeetingID = meeting.id
        }
    }
}
