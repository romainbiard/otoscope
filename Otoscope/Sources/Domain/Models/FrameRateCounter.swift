import Foundation

/// Counts frames over one-second windows.
struct FrameRateCounter {
    private(set) var framesPerSecond = 0
    private var frameCount = 0
    private var windowStart: Date?

    mutating func frameReceived(at date: Date) {
        let start = windowStart ?? date
        windowStart = start
        frameCount += 1
        let elapsed = date.timeIntervalSince(start)
        guard elapsed >= 1 else { return }
        framesPerSecond = Int((Double(frameCount) / elapsed).rounded())
        frameCount = 0
        windowStart = date
    }
}
