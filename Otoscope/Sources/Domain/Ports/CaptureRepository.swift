import Foundation

/// The captures kept by the app. Implementations are observable, so views follow their changes.
@MainActor
protocol CaptureRepository: AnyObject {
    /// Most recent first.
    var captures: [Capture] { get }

    @discardableResult func addPhoto(_ jpeg: Data) throws -> Capture
    @discardableResult func addVideo(movingFrom source: URL) throws -> Capture
    func delete(_ capture: Capture)
}
