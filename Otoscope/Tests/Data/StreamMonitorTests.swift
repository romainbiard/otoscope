import Foundation
import Testing
@testable import Otoscope

struct StreamMonitorTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    @Test func losesTheStreamAfterTwoSilentSeconds() {
        var monitor = StreamMonitor()
        monitor.frameReceived(at: start)
        _ = monitor.needsReconnection(at: start + 1)
        #expect(monitor.state == .live)

        _ = monitor.needsReconnection(at: start + 3)
        #expect(monitor.state == .lost)

        monitor.frameReceived(at: start + 4)
        #expect(monitor.state == .live)
    }

    @Test(arguments: [(5.0, false), (7.0, true)])
    func reconnectsAfterSixSilentSeconds(silence: TimeInterval, expected: Bool) {
        var monitor = StreamMonitor()
        monitor.connectionOpened(at: start)
        let needsReconnection = monitor.needsReconnection(at: start + silence)
        #expect(needsReconnection == expected)
        #expect(monitor.state == .connecting)
    }

    @Test func waitsAgainAfterReconnecting() {
        var monitor = StreamMonitor()
        monitor.connectionOpened(at: start)
        monitor.connectionOpened(at: start + 7)
        let needsReconnection = monitor.needsReconnection(at: start + 8)
        #expect(!needsReconnection)
    }
}
