import Foundation
import Observation

/// Keeps captures in the app's own folder, so the gallery needs no access to the photo library.
@MainActor @Observable
final class CaptureStore: CaptureRepository {
    private(set) var captures: [Capture] = []

    private let directory: URL

    init(directory: URL) {
        self.directory = directory
        reload()
    }

    @discardableResult
    func addPhoto(_ jpeg: Data) throws -> Capture {
        try add(.photo) { try jpeg.write(to: $0) }
    }

    @discardableResult
    func addVideo(movingFrom source: URL) throws -> Capture {
        try add(.video) { try FileManager.default.moveItem(at: source, to: $0) }
    }

    func delete(_ capture: Capture) {
        try? FileManager.default.removeItem(at: capture.url)
        reload()
    }

    private func add(_ kind: Capture.Kind, write: (URL) throws -> Void) throws -> Capture {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let capture = Capture(url: makeURL(for: kind), kind: kind, date: .now)
        try write(capture.url)
        reload()
        return capture
    }

    private func reload() {
        let urls = try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.creationDateKey]
        )
        captures = (urls ?? []).compactMap(Self.makeCapture).sorted { $0.date > $1.date }
    }

    private static func makeCapture(from url: URL) -> Capture? {
        guard let kind = Capture.Kind(rawValue: url.pathExtension.lowercased()) else { return nil }
        let date = try? url.resourceValues(forKeys: [.creationDateKey]).creationDate
        return Capture(url: url, kind: kind, date: date ?? .distantPast)
    }

    private func makeURL(for kind: Capture.Kind) -> URL {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let name = "otoscope-\(formatter.string(from: .now))-\(UUID().uuidString.prefix(4))"
        return directory.appending(path: name).appendingPathExtension(kind.rawValue)
    }
}
