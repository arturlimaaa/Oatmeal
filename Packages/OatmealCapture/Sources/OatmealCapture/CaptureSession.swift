import AVFoundation
import Foundation
import OatmealCore

/// Represents the state of an audio capture session.
public enum CaptureState: String, Sendable {
    case idle
    case preparing
    case recording
    case paused
    case stopping
    case stopped
    case failed
}

/// Describes an audio device available for capture.
public struct AudioDevice: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let isInput: Bool

    public init(id: String, name: String, isInput: Bool) {
        self.id = id
        self.name = name
        self.isInput = isInput
    }
}

/// Capture health report — used to detect silent failures.
public struct CaptureHealth: Sendable {
    public var isReceivingAudio: Bool
    public var averageLevel: Float
    public var peakLevel: Float
    public var droppedFrames: Int

    public init(isReceivingAudio: Bool = false, averageLevel: Float = 0, peakLevel: Float = 0, droppedFrames: Int = 0) {
        self.isReceivingAudio = isReceivingAudio
        self.averageLevel = averageLevel
        self.peakLevel = peakLevel
        self.droppedFrames = droppedFrames
    }
}

/// Protocol for observing capture events.
public protocol CaptureSessionDelegate: AnyObject, Sendable {
    func captureSession(_ session: CaptureSession, didChangeState state: CaptureState)
    func captureSession(_ session: CaptureSession, didUpdateHealth health: CaptureHealth)
    func captureSession(_ session: CaptureSession, didFailWithError error: Error)
    func captureSession(_ session: CaptureSession, didFinishWritingTo url: URL)
}

public enum CaptureError: LocalizedError {
    case noInputDevice
    case engineSetupFailed(String)
    case alreadyRecording
    case notRecording

    public var errorDescription: String? {
        switch self {
        case .noInputDevice:
            return "No audio input device available"
        case .engineSetupFailed(let reason):
            return "Audio engine setup failed: \(reason)"
        case .alreadyRecording:
            return "A recording is already in progress"
        case .notRecording:
            return "No recording in progress"
        }
    }
}

/// Manages a single audio capture session using AVAudioEngine.
///
/// Records microphone input to an M4A file. System audio capture via
/// ScreenCaptureKit will be added in a later slice for meeting detection.
public final class CaptureSession: @unchecked Sendable {
    public private(set) var state: CaptureState = .idle
    public private(set) var duration: TimeInterval = 0
    public private(set) var outputURL: URL?
    public weak var delegate: CaptureSessionDelegate?

    private var audioEngine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var startTime: Date?
    private var durationTimer: Timer?
    private var currentHealth = CaptureHealth()

    public init() {}

    /// Lists available audio input devices.
    public static func availableInputDevices() -> [AudioDevice] {
        AVCaptureDevice.DiscoverySession(
            deviceTypes: [.microphone],
            mediaType: .audio,
            position: .unspecified
        ).devices.map { device in
            AudioDevice(id: device.uniqueID, name: device.localizedName, isInput: true)
        }
    }

    /// Prepares the audio engine. Call before startRecording for faster start.
    public func prepare() async throws {
        guard state == .idle else { return }
        setState(.preparing)

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode

        // Check that we have an input device
        let format = inputNode.outputFormat(forBus: 0)
        guard format.channelCount > 0 else {
            setState(.failed)
            throw CaptureError.noInputDevice
        }

        self.audioEngine = engine
        setState(.idle)
    }

    /// Starts recording microphone audio to an M4A file in the given directory.
    public func startRecording(to directory: URL) async throws {
        guard state == .idle else {
            throw CaptureError.alreadyRecording
        }

        // Ensure output directory exists
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let timestamp = ISO8601DateFormatter().string(from: Date())
            .replacingOccurrences(of: ":", with: "-")
        let filename = "oatmeal_\(timestamp).m4a"
        let fileURL = directory.appendingPathComponent(filename)
        outputURL = fileURL

        let engine = audioEngine ?? AVAudioEngine()
        self.audioEngine = engine

        let inputNode = engine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        guard recordingFormat.channelCount > 0 else {
            setState(.failed)
            throw CaptureError.noInputDevice
        }

        // Create output file in AAC format
        let outputSettings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: recordingFormat.sampleRate,
            AVNumberOfChannelsKey: min(recordingFormat.channelCount, 1),
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            AVEncoderBitRateKey: 128_000
        ]

        let file: AVAudioFile
        do {
            file = try AVAudioFile(forWriting: fileURL, settings: outputSettings)
        } catch {
            setState(.failed)
            throw CaptureError.engineSetupFailed("Cannot create output file: \(error.localizedDescription)")
        }
        self.audioFile = file

        // Install tap to write audio buffers and track levels
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { [weak self] buffer, _ in
            guard let self else { return }
            do {
                try self.audioFile?.write(from: buffer)
            } catch {
                self.delegate?.captureSession(self, didFailWithError: error)
            }

            // Update audio levels
            self.updateLevels(from: buffer)
        }

        do {
            try engine.start()
        } catch {
            inputNode.removeTap(onBus: 0)
            setState(.failed)
            throw CaptureError.engineSetupFailed(error.localizedDescription)
        }

        startTime = Date()
        setState(.recording)
        startDurationTimer()
    }

    /// Stops recording and returns the URL of the recorded audio file.
    public func stopRecording() async throws -> URL? {
        guard state == .recording || state == .paused else {
            return nil
        }

        setState(.stopping)
        stopDurationTimer()

        if let start = startTime {
            duration = Date().timeIntervalSince(start)
        }

        // Stop engine and remove tap
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioFile = nil
        audioEngine = nil

        setState(.stopped)

        if let url = outputURL {
            delegate?.captureSession(self, didFinishWritingTo: url)
        }

        return outputURL
    }

    /// Returns the current health of the capture session.
    public func currentHealthSnapshot() -> CaptureHealth {
        currentHealth
    }

    /// Resets the session so it can be reused for another recording.
    public func reset() {
        stopDurationTimer()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine?.stop()
        audioFile = nil
        audioEngine = nil
        outputURL = nil
        startTime = nil
        duration = 0
        currentHealth = CaptureHealth()
        setState(.idle)
    }

    // MARK: - Private

    private func setState(_ newState: CaptureState) {
        state = newState
        delegate?.captureSession(self, didChangeState: newState)
    }

    private func startDurationTimer() {
        DispatchQueue.main.async { [weak self] in
            self?.durationTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                guard let self, let start = self.startTime else { return }
                self.duration = Date().timeIntervalSince(start)
                self.delegate?.captureSession(self, didUpdateHealth: self.currentHealth)
            }
        }
    }

    private func stopDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = nil
    }

    private func updateLevels(from buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        let frames = Int(buffer.frameLength)
        guard frames > 0 else { return }

        var sum: Float = 0
        var peak: Float = 0
        let data = channelData[0]

        for i in 0..<frames {
            let sample = abs(data[i])
            sum += sample
            if sample > peak { peak = sample }
        }

        let average = sum / Float(frames)
        currentHealth = CaptureHealth(
            isReceivingAudio: average > 0.001,
            averageLevel: average,
            peakLevel: peak,
            droppedFrames: currentHealth.droppedFrames
        )
    }
}
