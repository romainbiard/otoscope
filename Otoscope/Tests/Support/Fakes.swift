import UIKit
@testable import Otoscope

struct TestError: Error {}

@MainActor
final class FakeCamera: Camera {
    var onEvent: ((CameraEvent) -> Void)?
    private(set) var isRunning = false
    private(set) var startCount = 0

    func start() {
        isRunning = true
        startCount += 1
    }

    func stop() { isRunning = false }

    func goLive(with frame: VideoFrame = .sample()) {
        onEvent?(.stateChanged(.live))
        onEvent?(.frame(frame))
    }
}

final class FakeWiFiJoiner: WiFiJoining, @unchecked Sendable {
    var error: WiFiJoinError?
    var onJoin: (@MainActor () async -> Void)?
    private(set) var joinedPrefixes: [String] = []

    func join(networkPrefix: String) async throws(WiFiJoinError) {
        joinedPrefixes.append(networkPrefix)
        await onJoin?()
        if let error { throw error }
    }
}

struct FakePhotoLibrary: PhotoLibraryExporting {
    var isDenied = false

    func exportPhoto(_ jpeg: Data) async throws { if isDenied { throw TestError() } }
    func exportVideo(at url: URL) async throws { if isDenied { throw TestError() } }
}

@MainActor
final class FakeCaptureRepository: CaptureRepository {
    private(set) var captures: [Capture] = []
    var isFull = false

    func addPhoto(_ jpeg: Data) throws -> Capture { try add(.photo) }
    func addVideo(movingFrom source: URL) throws -> Capture { try add(.video) }
    func delete(_ capture: Capture) { captures.removeAll { $0 == capture } }

    private func add(_ kind: Capture.Kind) throws -> Capture {
        if isFull { throw TestError() }
        let capture = Capture(url: URL(filePath: "/\(UUID().uuidString)"), kind: kind, date: .now)
        captures.insert(capture, at: 0)
        return capture
    }
}

final class FakeAdjustmentsStore: ImageAdjustmentsStoring {
    var saved = ImageAdjustments()

    func load() -> ImageAdjustments { saved }
    func save(_ adjustments: ImageAdjustments) { saved = adjustments }
}

final class FakeSettingsStore: CameraSettingsStoring {
    var saved = CameraSettings()

    func load() -> CameraSettings { saved }
    func save(_ settings: CameraSettings) { saved = settings }
}

@MainActor
final class FakeRecorder: VideoRecording {
    private(set) var sizes: [CGSize] = []

    func append(_ image: UIImage) { sizes.append(image.size) }
    func finish() async throws -> URL {
        if sizes.isEmpty { throw TestError() }
        return URL(filePath: "/movie.mp4")
    }
}

extension VideoFrame {
    static func sample(width: CGFloat = 64, height: CGFloat = 48) -> VideoFrame {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: width, height: height)
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        return VideoFrame(image: image, jpeg: image.jpegData(compressionQuality: 1)!)
    }
}
