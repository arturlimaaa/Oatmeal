import Testing
import Foundation
@testable import OatmealCapture

@Suite("Capture Session Tests")
struct CaptureSessionTests {

    @Test("Initial state is idle")
    func initialState() {
        let session = CaptureSession()
        #expect(session.state == .idle)
        #expect(session.duration == 0)
        #expect(session.outputURL == nil)
    }

    @Test("Stop recording when idle returns nil")
    func stopWhenIdle() async throws {
        let session = CaptureSession()
        let url = try await session.stopRecording()
        #expect(url == nil)
        #expect(session.state == .idle)
    }

    @Test("Reset returns session to idle")
    func resetSession() {
        let session = CaptureSession()
        session.reset()
        #expect(session.state == .idle)
        #expect(session.duration == 0)
        #expect(session.outputURL == nil)
    }

    @Test("Health snapshot returns default when idle")
    func healthSnapshotIdle() {
        let session = CaptureSession()
        let health = session.currentHealthSnapshot()
        #expect(health.isReceivingAudio == false)
        #expect(health.averageLevel == 0)
        #expect(health.peakLevel == 0)
        #expect(health.droppedFrames == 0)
    }

    @Test("Start recording fails without input device or succeeds with one")
    func startRecordingRequiresDevice() async {
        let session = CaptureSession()
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("oatmeal-test-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: tempDir) }

        do {
            try await session.startRecording(to: tempDir)
            // If we get here, there's a mic — verify state and clean up
            #expect(session.state == .recording)
            #expect(session.outputURL != nil)
            let url = try await session.stopRecording()
            #expect(session.state == .stopped)
            if let url { try? FileManager.default.removeItem(at: url) }
        } catch {
            // No input device available — expected in CI
            #expect(session.state == .failed)
        }
    }
}
