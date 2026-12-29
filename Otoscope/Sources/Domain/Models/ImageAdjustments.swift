import UIKit

/// Rotation, mirroring and zoom, applied both to the preview and to saved captures.
struct ImageAdjustments: Equatable, Sendable {
    static let zoomRange: ClosedRange<CGFloat> = 1...5

    /// Clockwise quarter turns, from 0 to 3.
    private(set) var quarterTurns: Int
    private(set) var isMirrored: Bool
    private(set) var zoom: CGFloat = zoomRange.lowerBound

    init(quarterTurns: Int = 0, isMirrored: Bool = false) {
        self.quarterTurns = ((quarterTurns % 4) + 4) % 4
        self.isMirrored = isMirrored
    }

    var isZoomed: Bool { zoom > Self.zoomRange.lowerBound }

    mutating func rotate() { quarterTurns = (quarterTurns + 1) % 4 }
    mutating func toggleMirror() { isMirrored.toggle() }
    mutating func setZoom(_ value: CGFloat) {
        zoom = min(max(value, Self.zoomRange.lowerBound), Self.zoomRange.upperBound)
    }

    func apply(to frame: VideoFrame) -> VideoFrame {
        guard quarterTurns != 0 || isMirrored || isZoomed else { return frame }
        let image = render(frame.image)
        return VideoFrame(image: image, jpeg: image.jpegData(compressionQuality: 0.9) ?? frame.jpeg)
    }

    /// Zooming crops around the center without changing the output size, so it can vary while recording.
    private func render(_ image: UIImage) -> UIImage {
        let size = image.size
        let isSideways = !quarterTurns.isMultiple(of: 2)
        let canvas = isSideways ? CGSize(width: size.height, height: size.width) : size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1

        return UIGraphicsImageRenderer(size: canvas, format: format).image { renderer in
            let context = renderer.cgContext
            context.translateBy(x: canvas.width / 2, y: canvas.height / 2)
            context.scaleBy(x: zoom, y: zoom)
            context.rotate(by: CGFloat(quarterTurns) * .pi / 2)
            if isMirrored { context.scaleBy(x: -1, y: 1) }
            image.draw(in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
        }
    }
}
