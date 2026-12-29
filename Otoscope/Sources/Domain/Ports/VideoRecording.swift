import UIKit

/// A recording in progress.
@MainActor
protocol VideoRecording: AnyObject {
    func append(_ image: UIImage)

    /// Returns the location of the finished movie. The caller is responsible for moving it.
    func finish() async throws -> URL
}
