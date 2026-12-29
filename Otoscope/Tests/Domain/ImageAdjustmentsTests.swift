import UIKit
import Testing
@testable import Otoscope

struct ImageAdjustmentsTests {
    private let frame = VideoFrame.sample(width: 64, height: 48)

    @Test func leavesFrameUntouchedByDefault() {
        #expect(ImageAdjustments().apply(to: frame).jpeg == frame.jpeg)
    }

    @Test func fourRotationsComeBackToTheStart() {
        var adjustments = ImageAdjustments()
        adjustments.rotate()
        #expect(adjustments.apply(to: frame).image.size == CGSize(width: 48, height: 64))
        for _ in 0..<3 { adjustments.rotate() }
        #expect(adjustments == ImageAdjustments())
    }

    @Test func zoomKeepsSizeAndStaysInRange() {
        var adjustments = ImageAdjustments(isMirrored: true)
        adjustments.setZoom(3)
        #expect(adjustments.apply(to: frame).image.size == frame.image.size)
        adjustments.setZoom(12)
        #expect(adjustments.zoom == 5)
        adjustments.setZoom(0.2)
        #expect(!adjustments.isZoomed)
    }

    @Test(arguments: [(-1, 3), (4, 0), (7, 3)])
    func normalizesQuarterTurns(input: Int, expected: Int) {
        #expect(ImageAdjustments(quarterTurns: input).quarterTurns == expected)
    }
}
