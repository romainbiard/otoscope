import Foundation

/// Copies captures to the user's photo library.
protocol PhotoLibraryExporting: Sendable {
    func exportPhoto(_ jpeg: Data) async throws
    func exportVideo(at url: URL) async throws
}
