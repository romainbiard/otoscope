import Foundation
import Observation

/// State and actions of the camera screen.
@MainActor @Observable
final class CameraViewModel {
    enum WiFiStatus: Equatable {
        case idle
        case joining
        case failed(WiFiJoinError)
    }

    /// Short-lived message about the last action.
    enum Notice: Equatable {
        case photoSaved
        case videoSaved
        /// The capture is in the app's gallery, but could not be copied to the photo library.
        case savedToGalleryOnly
        case saveFailed
    }

    struct Delays {
        /// Leaves time for an already joined camera to show up before asking to join its Wi-Fi.
        var beforeAutoJoin: Duration = .seconds(3.2)
        /// Lets iOS finish configuring the network once joined.
        var afterJoin: Duration = .seconds(1)
        var notice: Duration = .seconds(2)
    }

    private(set) var streamState: StreamState = .connecting
    private(set) var wifiStatus: WiFiStatus = .idle
    /// Last picture, with the user's adjustments. `nil` unless the stream is live.
    private(set) var frame: VideoFrame?
    private(set) var battery: BatteryStatus?
    private(set) var notice: Notice?
    private(set) var adjustments: ImageAdjustments
    private(set) var settings: AppSettings

    var framesPerSecond: Int { frameRate.framesPerSecond }
    var isRecording: Bool { recorder != nil }
    var canTakePhoto: Bool { frame != nil }
    /// A recording can always be stopped, even after losing the signal.
    var canToggleRecording: Bool { isRecording || frame != nil }
    /// Turning the picture would change the size of the movie being recorded.
    var canChangeOrientation: Bool { !isRecording }

    private var originalFrame: VideoFrame?
    private var frameRate = FrameRateCounter()
    private var recorder: (any VideoRecording)?
    private var noticeDismissal: Task<Void, Never>?

    private let camera: any Camera
    private let wifi: any WiFiJoining
    private let captures: any CaptureRepository
    private let photoLibrary: any PhotoLibraryExporting
    private let adjustmentsStore: any ImageAdjustmentsStoring
    private let settingsStore: any AppSettingsStoring
    private let makeRecorder: (CGSize) throws -> any VideoRecording
    private let delays: Delays

    init(
        camera: any Camera,
        wifi: any WiFiJoining,
        captures: any CaptureRepository,
        photoLibrary: any PhotoLibraryExporting,
        adjustmentsStore: any ImageAdjustmentsStoring,
        settingsStore: any AppSettingsStoring,
        makeRecorder: @escaping (CGSize) throws -> any VideoRecording,
        delays: Delays = Delays()
    ) {
        self.camera = camera
        self.wifi = wifi
        self.captures = captures
        self.photoLibrary = photoLibrary
        self.adjustmentsStore = adjustmentsStore
        self.settingsStore = settingsStore
        self.makeRecorder = makeRecorder
        self.delays = delays
        adjustments = adjustmentsStore.load()
        settings = settingsStore.load()
        camera.onEvent = { [weak self] in self?.handle($0) }
    }
}

// MARK: - Connection

extension CameraViewModel {
    /// Starts the camera, and joins its Wi-Fi network if no picture arrives.
    func start() async {
        camera.start()
        try? await Task.sleep(for: delays.beforeAutoJoin)
        guard !Task.isCancelled, frame == nil else { return }
        await joinWiFi()
    }

    func resume() {
        if !camera.isRunning { camera.start() }
    }

    func suspend() {
        camera.stop()
    }

    func joinWiFi() async {
        guard wifiStatus != .joining else { return }
        wifiStatus = .joining
        let networkPrefix = settings.networkPrefix
        do {
            try await wifi.join(networkPrefix: networkPrefix)
            wifiStatus = .idle
            try? await Task.sleep(for: delays.afterJoin)
            camera.start()
        } catch {
            wifiStatus = .failed(error)
            // The user corrected the name in the meantime.
            if networkPrefix != settings.networkPrefix { await joinWiFi() }
        }
    }

    /// Saves the settings, and tries a new network right away unless the camera is already connected.
    func update(_ newSettings: AppSettings) async {
        let isNewNetwork = newSettings.networkPrefix != settings.networkPrefix
        settings = newSettings
        settingsStore.save(newSettings)
        if isNewNetwork, frame == nil { await joinWiFi() }
    }

    private func handle(_ event: CameraEvent) {
        switch event {
        case .stateChanged(let state):
            streamState = state
            if state == .live { wifiStatus = .idle } else { clearStream() }
        case .frame(let newFrame):
            originalFrame = newFrame
            frameRate.frameReceived(at: .now)
            let adjusted = adjustments.apply(to: newFrame)
            frame = adjusted
            recorder?.append(adjusted.image)
        case .battery(let status):
            battery = status
        }
    }

    /// Forgets the last picture, so the screen shows a loading state rather than a frozen image.
    private func clearStream() {
        originalFrame = nil
        frame = nil
        battery = nil
        frameRate = FrameRateCounter()
    }
}

// MARK: - Adjustments

extension CameraViewModel {
    func rotate() {
        guard canChangeOrientation else { return }
        adjust { $0.rotate() }
    }

    func toggleMirror() {
        guard canChangeOrientation else { return }
        adjust { $0.toggleMirror() }
    }

    func setZoom(_ zoom: CGFloat) {
        adjust { $0.setZoom(zoom) }
    }

    private func adjust(_ change: (inout ImageAdjustments) -> Void) {
        change(&adjustments)
        adjustmentsStore.save(adjustments)
        frame = originalFrame.map(adjustments.apply)
    }
}

// MARK: - Captures

extension CameraViewModel {
    func takePhoto() async {
        guard let jpeg = frame?.jpeg else { return }
        do {
            try captures.addPhoto(jpeg)
        } catch {
            return show(.saveFailed)
        }
        await export(notice: .photoSaved) { try await photoLibrary.exportPhoto(jpeg) }
    }

    func toggleRecording() async {
        if let recorder {
            self.recorder = nil
            await save(recorder)
        } else if let size = frame?.image.size {
            do { recorder = try makeRecorder(size) } catch { show(.saveFailed) }
        }
    }

    private func save(_ recording: any VideoRecording) async {
        let video: Capture
        do {
            video = try captures.addVideo(movingFrom: await recording.finish())
        } catch {
            return show(.saveFailed)
        }
        await export(notice: .videoSaved) { try await photoLibrary.exportVideo(at: video.url) }
    }

    private func export(notice: Notice, operation: () async throws -> Void) async {
        guard settings.copiesToPhotos else { return show(notice) }
        do {
            try await operation()
            show(notice)
        } catch {
            show(.savedToGalleryOnly)
        }
    }

    private func show(_ notice: Notice) {
        self.notice = notice
        noticeDismissal?.cancel()
        noticeDismissal = Task { [weak self, delay = delays.notice] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            self?.notice = nil
        }
    }
}
