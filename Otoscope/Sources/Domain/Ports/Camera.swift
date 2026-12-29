import Foundation

enum StreamState: Equatable, Sendable {
    /// No picture received yet.
    case connecting
    case live
    /// Pictures were coming in, then stopped.
    case lost
}

enum CameraEvent: Sendable {
    case stateChanged(StreamState)
    case frame(VideoFrame)
    case battery(BatteryStatus)
}

/// A live camera that reconnects by itself until it is stopped.
@MainActor
protocol Camera: AnyObject {
    var onEvent: ((CameraEvent) -> Void)? { get set }
    var isRunning: Bool { get }

    /// Starts streaming, or restarts from scratch if already running.
    func start()
    func stop()
}
