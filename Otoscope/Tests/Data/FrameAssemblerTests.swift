import Foundation
import Testing
@testable import Otoscope

struct FrameAssemblerTests {
    private enum Kind: UInt8 { case first = 1, last = 2, middle = 3 }

    private func packet(_ kind: Kind, frame: UInt8 = 1, index: UInt8, body: [UInt8]) -> Data {
        var header = [UInt8](repeating: 0, count: 24)
        header[0] = 0x66
        header[1] = kind.rawValue
        header[3] = frame
        header[12] = index
        header[14] = UInt8(body.count)
        return Data(header + body)
    }

    /// Everything a new assembler returns for these packets.
    private func pictures(from packets: Data...) -> [Data] {
        var assembler = FrameAssembler()
        return packets.compactMap { assembler.feed($0) }
    }

    @Test func joinsFragmentsAndTrimsPadding() {
        let pictures = pictures(
            from: packet(.first, index: 0, body: [0xFF, 0xD8, 1, 2]),
            packet(.middle, index: 1, body: [3, 4]),
            packet(.last, index: 2, body: [0xFF, 0xD9, 0, 0])
        )
        #expect(pictures == [Data([0xFF, 0xD8, 1, 2, 3, 4, 0xFF, 0xD9])])
    }

    @Test func acceptsFragmentsOutOfOrder() {
        let pictures = pictures(
            from: packet(.first, index: 0, body: [0xFF, 0xD8]),
            packet(.middle, index: 2, body: [2]),
            packet(.middle, index: 1, body: [1]),
            packet(.last, index: 3, body: [0xFF, 0xD9])
        )
        #expect(pictures == [Data([0xFF, 0xD8, 1, 2, 0xFF, 0xD9])])
    }

    @Test func dropsFrameWithMissingFragment() {
        let pictures = pictures(
            from: packet(.first, index: 0, body: [0xFF, 0xD8]),
            packet(.last, index: 2, body: [0xFF, 0xD9])
        )
        #expect(pictures.isEmpty)
    }

    @Test func doesNotMixFrames() {
        let pictures = pictures(
            from: packet(.first, frame: 1, index: 0, body: [0xFF, 0xD8]),
            packet(.last, frame: 2, index: 1, body: [0xFF, 0xD9])
        )
        #expect(pictures.isEmpty)
    }

    @Test func ignoresUnknownPackets() {
        #expect(pictures(from: Data(), Data(repeating: 0x42, count: 100)).isEmpty)
    }
}
