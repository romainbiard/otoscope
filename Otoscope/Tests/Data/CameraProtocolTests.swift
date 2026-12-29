import Foundation
import Testing
@testable import Otoscope

struct CameraProtocolTests {
    /// Beginning of a reply sent by a real camera, padded to its original 88 bytes.
    private let reply: [UInt8] = [
        0x99, 0x99, 0x17, 0x10, 0xF2, 0x05, 0, 0, 0x5A, 0x10, 0x01, 0x05, 0x40, 0,
        0, 0, 0x64, 0, 0x01, 0, 0, 0, 0, 0, 0x52, 0, 0, 0x40,
    ] + [UInt8](repeating: 0, count: 60)

    @Test func commandsMatchCapturedTraffic() {
        let padding = [UInt8](repeating: 0, count: 21)
        #expect(CameraProtocol.startStream == Data([0x99, 0x99, 0x01] + padding))
        #expect(CameraProtocol.stopStream == Data([0x99, 0x99, 0x02] + padding))
        #expect(CameraProtocol.statusRequest(sequence: 0x05F2)
            == Data([0x99, 0x99, 0x17, 0x10, 0xF2, 0x05] + [UInt8](repeating: 0, count: 18)))
    }

    @Test func parsesBattery() {
        #expect(CameraProtocol.parseBattery(fromStatusReply: Data(reply))
            == BatteryStatus(percent: 100, millivolts: 4186))
    }

    @Test func rejectsOtherCommandsAndInvalidReplies() {
        var otherCommand = reply
        otherCommand[2] = 0x60
        var impossibleLevel = reply
        impossibleLevel[16] = 0xFF

        for invalid in [otherCommand, impossibleLevel, Array(reply.prefix(10)), []] {
            #expect(CameraProtocol.parseBattery(fromStatusReply: Data(invalid)) == nil)
        }
    }
}
