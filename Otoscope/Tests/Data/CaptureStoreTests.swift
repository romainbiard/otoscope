import Foundation
import Testing
@testable import Otoscope

@MainActor
struct CaptureStoreTests {
    private let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)

    @Test func keepsCapturesBetweenLaunches() throws {
        let movie = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).mp4")
        try Data([1]).write(to: movie)

        let store = CaptureStore(directory: directory)
        #expect(store.captures.isEmpty)
        let photo = try store.addPhoto(Data([1, 2, 3]))
        try store.addVideo(movingFrom: movie)

        let reopened = CaptureStore(directory: directory)
        #expect(Set(reopened.captures.map(\.kind)) == [.photo, .video])
        #expect(try Data(contentsOf: photo.url) == Data([1, 2, 3]))
        #expect(!FileManager.default.fileExists(atPath: movie.path))
    }

    @Test func deletesCaptures() throws {
        let store = CaptureStore(directory: directory)
        try store.addPhoto(Data([1]))
        store.delete(try #require(store.captures.first))
        #expect(store.captures.isEmpty)
        #expect(CaptureStore(directory: directory).captures.isEmpty)
    }
}
