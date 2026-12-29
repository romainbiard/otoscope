import AVFoundation
import Testing
@testable import Otoscope

@MainActor
struct VideoRecorderTests {
    @Test func writesAPlayableMovie() async throws {
        let frame = VideoFrame.sample(width: 640, height: 480)
        let recorder = try VideoRecorder(size: frame.image.size)
        let start = Date.now
        for index in 0..<10 {
            recorder.append(frame.image, at: start + Double(index) / 10)
            try await Task.sleep(for: .milliseconds(20))
        }
        let url = try await recorder.finish()
        defer { try? FileManager.default.removeItem(at: url) }

        let track = try #require(try await AVURLAsset(url: url).loadTracks(withMediaType: .video).first)
        #expect(try await track.load(.naturalSize) == CGSize(width: 640, height: 480))
        #expect(try await track.load(.timeRange).duration.seconds >= 0.9)
    }

    @Test func failsWithoutAnyFrame() async throws {
        let recorder = try VideoRecorder(size: CGSize(width: 640, height: 480))
        await #expect(throws: (any Error).self) { try await recorder.finish() }
    }
}
