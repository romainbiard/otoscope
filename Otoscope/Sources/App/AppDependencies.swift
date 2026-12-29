import Foundation

/// Composition root: the only place where concrete implementations are chosen.
@MainActor
final class AppDependencies {
    let captures: any CaptureRepository
    let cameraViewModel: CameraViewModel

    init() {
        captures = CaptureStore(directory: .documentsDirectory.appending(path: "Captures"))
        cameraViewModel = CameraViewModel(
            camera: Self.makeCamera(),
            wifi: HotspotWiFiJoiner(),
            captures: captures,
            photoLibrary: PhotoLibraryExporter(),
            adjustmentsStore: ImageAdjustmentsStore(),
            settingsStore: CameraSettingsStore(),
            makeRecorder: { try VideoRecorder(size: $0) }
        )
    }

    private static func makeCamera() -> any Camera {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(DemoCamera.launchArgument) { return DemoCamera() }
        #endif
        return OtoscopeCamera()
    }
}
