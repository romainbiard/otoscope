import Foundation

/// Decides, from the time of the last picture, whether the stream is alive and when to reconnect.
struct StreamMonitor {
    static let lostAfter: TimeInterval = 2
    static let reconnectAfter: TimeInterval = 6

    private(set) var state: StreamState = .connecting
    private var lastFrame = Date.distantPast
    private var lastConnection = Date.distantPast

    mutating func connectionOpened(at date: Date) {
        lastConnection = date
    }

    mutating func frameReceived(at date: Date) {
        lastFrame = date
        state = .live
    }

    /// Updates `state` and returns whether a new connection is needed.
    mutating func needsReconnection(at date: Date) -> Bool {
        if state == .live, date.timeIntervalSince(lastFrame) > Self.lostAfter { state = .lost }
        return state != .live && date.timeIntervalSince(max(lastFrame, lastConnection)) > Self.reconnectAfter
    }
}
