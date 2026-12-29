import UIKit
import Testing
@testable import Otoscope

@MainActor
struct CameraViewModelTests {
    private let camera = FakeCamera()
    private let wifi = FakeWiFiJoiner()
    private let captures = FakeCaptureRepository()
    private let store = FakeAdjustmentsStore()
    private let settingsStore = FakeSettingsStore()
    private let recorder = FakeRecorder()

    private func makeViewModel(photosDenied: Bool = false) -> CameraViewModel {
        CameraViewModel(
            camera: camera,
            wifi: wifi,
            captures: captures,
            photoLibrary: FakePhotoLibrary(isDenied: photosDenied),
            adjustmentsStore: store,
            settingsStore: settingsStore,
            makeRecorder: { [recorder] _ in recorder },
            delays: .init(beforeAutoJoin: .zero, afterJoin: .zero, notice: .seconds(60))
        )
    }

    // MARK: Connection

    @Test func losingTheSignalClearsThePictureUntilANewOneArrives() {
        let viewModel = makeViewModel()
        camera.goLive()
        camera.onEvent?(.battery(BatteryStatus(percent: 50, millivolts: 3_800)))
        #expect(viewModel.frame != nil)
        #expect(viewModel.battery != nil)

        camera.onEvent?(.stateChanged(.lost))
        #expect(viewModel.streamState == .lost)
        #expect(viewModel.frame == nil)
        #expect(viewModel.battery == nil)
        #expect(!viewModel.canTakePhoto)

        camera.goLive()
        #expect(viewModel.frame != nil)
    }

    @Test func joinsWiFiThenRestartsWhenNoPictureArrives() async {
        let viewModel = makeViewModel()
        await viewModel.start()
        #expect(wifi.joinedPrefixes == ["Enjoy-"])
        #expect(camera.startCount == 2)
        #expect(viewModel.wifiStatus == .idle)
    }

    @Test func doesNotJoinWiFiWhenAlreadyLive() async {
        let viewModel = makeViewModel()
        camera.goLive()
        await viewModel.start()
        #expect(wifi.joinedPrefixes.isEmpty)
    }

    @Test func reportsWiFiFailureUntilTheStreamIsLive() async {
        wifi.error = .denied
        let viewModel = makeViewModel()
        await viewModel.joinWiFi()
        #expect(viewModel.wifiStatus == .failed(.denied))
        #expect(camera.startCount == 0)

        camera.goLive()
        #expect(viewModel.wifiStatus == .idle)
    }

    @Test func stopsInBackgroundAndResumesOnce() {
        let viewModel = makeViewModel()
        viewModel.resume()
        viewModel.resume()
        #expect(camera.startCount == 1)
        viewModel.suspend()
        #expect(!camera.isRunning)
    }

    // MARK: Settings

    @Test func savesSettingsAndJoinsTheNewNetwork() async throws {
        let viewModel = makeViewModel()
        let settings = try #require(AppSettings(networkPrefix: "Camera-"))
        await viewModel.update(settings)
        #expect(settingsStore.saved == settings)
        #expect(wifi.joinedPrefixes == ["Camera-"])
    }

    @Test func changingSettingsDoesNotInterruptTheStream() async throws {
        let viewModel = makeViewModel()
        camera.goLive()
        await viewModel.update(try #require(AppSettings(networkPrefix: "Camera-")))
        #expect(wifi.joinedPrefixes.isEmpty)
        #expect(viewModel.frame != nil)
    }

    @Test func retriesWithSettingsChangedWhileJoining() async throws {
        let viewModel = makeViewModel()
        let settings = try #require(AppSettings(networkPrefix: "Camera-"))
        wifi.error = .networkNotFound(code: 8)
        wifi.onJoin = { await viewModel.update(settings) }
        await viewModel.joinWiFi()
        #expect(wifi.joinedPrefixes == ["Enjoy-", "Camera-"])
    }

    @Test func changingOtherSettingsDoesNotJoinWiFi() async throws {
        let viewModel = makeViewModel()
        await viewModel.update(try #require(AppSettings(networkPrefix: "Enjoy-", copiesToPhotos: false)))
        #expect(!settingsStore.saved.copiesToPhotos)
        #expect(wifi.joinedPrefixes.isEmpty)
    }

    // MARK: Adjustments

    @Test func appliesAndSavesOrientation() {
        let viewModel = makeViewModel()
        camera.goLive(with: .sample(width: 64, height: 48))
        viewModel.rotate()
        viewModel.toggleMirror()
        #expect(viewModel.frame?.image.size == CGSize(width: 48, height: 64))
        #expect(store.saved == ImageAdjustments(quarterTurns: 1, isMirrored: true))
    }

    // MARK: Captures

    @Test func savesPhoto() async {
        let viewModel = makeViewModel()
        await viewModel.takePhoto()
        #expect(captures.captures.isEmpty)

        camera.goLive()
        await viewModel.takePhoto()
        #expect(captures.captures.map(\.kind) == [.photo])
        #expect(viewModel.notice == .photoSaved)
    }

    @Test func keepsPhotoInGalleryWithoutAccessToPhotos() async {
        let viewModel = makeViewModel(photosDenied: true)
        camera.goLive()
        await viewModel.takePhoto()
        #expect(captures.captures.count == 1)
        #expect(viewModel.notice == .savedToGalleryOnly)
    }

    @Test func doesNotCopyToPhotosWhenTurnedOff() async throws {
        settingsStore.saved = try #require(AppSettings(networkPrefix: "Enjoy-", copiesToPhotos: false))
        // This photo library refuses everything: using it would change the notice.
        let viewModel = makeViewModel(photosDenied: true)
        camera.goLive()
        await viewModel.takePhoto()
        #expect(captures.captures.count == 1)
        #expect(viewModel.notice == .photoSaved)
    }

    @Test func reportsWhenAPhotoCannotBeSaved() async {
        captures.isFull = true
        let viewModel = makeViewModel()
        camera.goLive()
        await viewModel.takePhoto()
        #expect(viewModel.notice == .saveFailed)
    }

    @Test func recordsFramesAndKeepsTheirSize() async {
        let viewModel = makeViewModel()
        camera.goLive()
        await viewModel.toggleRecording()
        #expect(viewModel.isRecording)

        viewModel.rotate()
        camera.goLive()
        #expect(recorder.sizes == [CGSize(width: 64, height: 48)])

        await viewModel.toggleRecording()
        #expect(!viewModel.isRecording)
        #expect(captures.captures.map(\.kind) == [.video])
        #expect(viewModel.notice == .videoSaved)
    }

    @Test func recordingCanBeStoppedAfterLosingTheSignal() async {
        let viewModel = makeViewModel()
        #expect(!viewModel.canToggleRecording)
        camera.goLive()
        await viewModel.toggleRecording()
        camera.goLive()
        camera.onEvent?(.stateChanged(.lost))
        #expect(viewModel.canToggleRecording)

        await viewModel.toggleRecording()
        #expect(captures.captures.count == 1)
    }
}
