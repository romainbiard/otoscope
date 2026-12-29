import Foundation
import Testing
@testable import Otoscope

struct FrameRateCounterTests {
    @Test func countsFramesPerSecond() {
        var counter = FrameRateCounter()
        let start = Date(timeIntervalSinceReferenceDate: 0)
        for index in 0...40 { counter.frameReceived(at: start + Double(index) / 20) }
        #expect((19...21).contains(counter.framesPerSecond))
    }
}
