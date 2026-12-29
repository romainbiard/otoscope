import Foundation

/// Rebuilds JPEG pictures from the fragments sent by the camera. See PROTOCOL.md for the packet layout.
struct FrameAssembler {
    private enum FragmentKind: UInt8 {
        case first = 1
        case last = 2
        case middle = 3
    }

    private static let magic: UInt8 = 0x66
    private static let headerLength = 24
    private static let jpegStart: [UInt8] = [0xFF, 0xD8]
    private static let jpegEnd: [UInt8] = [0xFF, 0xD9]

    private var fragments: [Int: ArraySlice<UInt8>] = [:]
    private var frameNumber: UInt8?

    /// Returns a complete JPEG once its last fragment arrives, or `nil` if it is unfinished or damaged.
    mutating func feed(_ datagram: Data) -> Data? {
        let bytes = [UInt8](datagram)
        guard bytes.count > Self.headerLength, bytes[0] == Self.magic,
              let kind = FragmentKind(rawValue: bytes[1]) else { return nil }

        if kind == .first {
            fragments.removeAll()
            frameNumber = bytes[3]
        }
        guard frameNumber == bytes[3] else { return nil }

        let index = bytes.littleEndianUInt16(at: 12)
        let length = bytes.littleEndianUInt16(at: 14)
        fragments[index] = bytes.dropFirst(Self.headerLength).prefix(length)

        guard kind == .last else { return nil }
        defer {
            fragments.removeAll()
            frameNumber = nil
        }
        return assembledJPEG()
    }

    private func assembledJPEG() -> Data? {
        var jpeg: [UInt8] = []
        for index in 0..<fragments.count {
            guard let fragment = fragments[index] else { return nil }
            jpeg += fragment
        }
        while jpeg.last == 0 { jpeg.removeLast() }
        guard jpeg.starts(with: Self.jpegStart), jpeg.suffix(2) == Self.jpegEnd[...] else { return nil }
        return Data(jpeg)
    }
}
