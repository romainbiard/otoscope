import Foundation
import Network

/// Where to reach the camera.
struct CameraEndpoint: Sendable {
    var host = "192.168.0.10"
    var videoPort: UInt16 = 8032
    var controlPort: UInt16 = 50000
    /// The camera's network has no Internet access: unless told otherwise, iOS may route packets over cellular.
    var interface: NWInterface.InterfaceType? = .wifi
}

/// Commands understood by the camera. See PROTOCOL.md for the full description.
enum CameraProtocol {
    /// Starts the stream, and keeps it alive when repeated.
    static let startStream = command(0x01)
    static let stopStream = command(0x02)

    private static let commandLength = 24
    private static let statusCommand: UInt8 = 0x17

    static func statusRequest(sequence: UInt16) -> Data {
        command(statusCommand, 0x10, UInt8(truncatingIfNeeded: sequence), UInt8(sequence >> 8))
    }

    static func parseBattery(fromStatusReply reply: Data) -> BatteryStatus? {
        let bytes = [UInt8](reply)
        guard bytes.count > 16, bytes.starts(with: [0x99, 0x99, statusCommand]), bytes[16] <= 100 else { return nil }
        return BatteryStatus(percent: Int(bytes[16]), millivolts: bytes.littleEndianUInt16(at: 8))
    }

    private static func command(_ body: UInt8...) -> Data {
        let bytes = [0x99, 0x99] + body
        return Data(bytes + [UInt8](repeating: 0, count: commandLength - bytes.count))
    }
}

extension [UInt8] {
    func littleEndianUInt16(at index: Int) -> Int {
        Int(self[index]) | Int(self[index + 1]) << 8
    }
}
