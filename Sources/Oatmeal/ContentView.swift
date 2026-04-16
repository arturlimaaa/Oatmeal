import SwiftUI
import OatmealUI
import OatmealCore

struct ContentView: View {
    let appState: AppState

    var body: some View {
        NavigationSplitView {
            SidebarView(appState: appState)
                .frame(minWidth: 220)
        } detail: {
            detailView
        }
    }

    @ViewBuilder
    private var detailView: some View {
        if appState.coordinator.isRecording {
            RecordingView(coordinator: appState.coordinator)
        } else if let meeting = appState.selectedMeeting {
            MeetingDetailView(
                meeting: meeting,
                pipeline: appState.coordinator.pipeline
            )
        } else if appState.coordinator.currentMeeting != nil,
                  appState.coordinator.pipeline.isProcessing {
            // Just stopped recording, pipeline is running
            if let meeting = appState.coordinator.currentMeeting {
                MeetingDetailView(
                    meeting: meeting,
                    pipeline: appState.coordinator.pipeline
                )
            }
        } else if appState.recentMeetings.isEmpty {
            EmptyStateView(
                systemImage: "waveform.circle",
                title: "No meetings yet",
                message: "Start a Quick Note to capture your first meeting. Add your API keys in Settings first.",
                actionTitle: "Open Settings"
            ) {
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            }
        } else {
            EmptyStateView(
                systemImage: "doc.text",
                title: "Select a meeting",
                message: "Choose a meeting from the sidebar to view its notes."
            )
        }
    }
}

struct SidebarView: View {
    let appState: AppState

    var body: some View {
        List(selection: Binding(
            get: { appState.selectedMeetingID },
            set: { appState.selectedMeetingID = $0 }
        )) {
            if appState.coordinator.isRecording {
                Section("Recording") {
                    HStack(spacing: OatmealSpacing.sm) {
                        Circle()
                            .fill(.red)
                            .frame(width: 8, height: 8)
                        Text(appState.coordinator.currentMeeting?.title ?? "Quick Note")
                            .font(OatmealTypography.body)
                    }
                }
            }

            Section("Meetings") {
                if appState.recentMeetings.isEmpty {
                    Text("No meetings")
                        .font(OatmealTypography.caption)
                        .foregroundStyle(OatmealColors.textTertiary)
                } else {
                    ForEach(appState.recentMeetings) { meeting in
                        NavigationLink(value: meeting.id) {
                            VStack(alignment: .leading, spacing: OatmealSpacing.xs) {
                                HStack {
                                    Text(meeting.title)
                                        .font(OatmealTypography.body)
                                    Spacer()
                                    stateIndicator(meeting.state)
                                }
                                Text(meeting.createdAt, style: .relative)
                                    .font(OatmealTypography.caption)
                                    .foregroundStyle(OatmealColors.textSecondary)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .toolbar {
            ToolbarItem {
                Button {
                    Task { await appState.coordinator.startQuickNote() }
                } label: {
                    Label("Quick Note", systemImage: "plus")
                }
                .disabled(appState.coordinator.isRecording)
            }
        }
    }

    @ViewBuilder
    private func stateIndicator(_ state: MeetingState) -> some View {
        switch state {
        case .processing:
            ProgressView()
                .controlSize(.mini)
        case .failed:
            Image(systemName: "exclamationmark.circle")
                .foregroundStyle(.red)
                .font(.caption)
        case .processed:
            Image(systemName: "checkmark.circle")
                .foregroundStyle(.green)
                .font(.caption)
        default:
            EmptyView()
        }
    }
}
