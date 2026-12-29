#if DEBUG
import UIKit

/// Simulated camera, to work on the interface without the hardware.
@MainActor
final class DemoCamera: Camera {
    static let launchArgument = "-demo-camera"

    var onEvent: ((CameraEvent) -> Void)?
    var isRunning: Bool { stream != nil }

    private var stream: Task<Void, Never>?

    func start() {
        stop()
        onEvent?(.stateChanged(.connecting))
        stream = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            self?.onEvent?(.stateChanged(.live))
            self?.onEvent?(.battery(BatteryStatus(percent: 80, millivolts: 4_000)))
            var step = 0
            while !Task.isCancelled {
                self?.onEvent?(.frame(Self.makeFrame(step: step)))
                step += 1
                try? await Task.sleep(for: .milliseconds(60))
            }
        }
    }

    func stop() {
        stream?.cancel()
        stream = nil
    }

    private static func makeFrame(step: Int) -> VideoFrame {
        let size = CGSize(width: 640, height: 480)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.35, green: 0.16, blue: 0.12, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            let radius = 120 + 20 * sin(Double(step) / 10)
            UIColor(red: 0.85, green: 0.55, blue: 0.42, alpha: 1).setFill()
            context.cgContext.fillEllipse(
                in: CGRect(x: 260 - radius, y: 240 - radius, width: radius * 2, height: radius * 2)
            )
        }
        return VideoFrame(image: image, jpeg: image.jpegData(compressionQuality: 0.8) ?? Data())
    }
}
#endif
