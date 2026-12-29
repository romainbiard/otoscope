import AVFoundation
import UIKit

/// Encodes pictures to an H.264 movie, timed by when they are received.
@MainActor
final class VideoRecorder: VideoRecording {
    enum RecordingError: Error { case cannotStart, cannotFinish }

    private let url = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).mp4")
    private let writer: AVAssetWriter
    private let input: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private var startDate: Date?

    init(size: CGSize) throws {
        writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: size.width,
            AVVideoHeightKey: size.height,
        ])
        input.expectsMediaDataInRealTime = true
        adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: size.width,
            kCVPixelBufferHeightKey as String: size.height,
        ])

        guard writer.canAdd(input) else { throw RecordingError.cannotStart }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? RecordingError.cannotStart }
        writer.startSession(atSourceTime: .zero)
    }

    func append(_ image: UIImage) {
        append(image, at: .now)
    }

    func append(_ image: UIImage, at date: Date) {
        guard writer.status == .writing, input.isReadyForMoreMediaData,
              let picture = image.cgImage, let buffer = makePixelBuffer(from: picture) else { return }
        let start = startDate ?? date
        startDate = start
        let time = CMTime(seconds: date.timeIntervalSince(start), preferredTimescale: 600)
        adaptor.append(buffer, withPresentationTime: time)
    }

    func finish() async throws -> URL {
        guard writer.status == .writing, startDate != nil else {
            writer.cancelWriting()
            throw writer.error ?? RecordingError.cannotFinish
        }
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? RecordingError.cannotFinish }
        return url
    }

    private func makePixelBuffer(from picture: CGImage) -> CVPixelBuffer? {
        guard let pool = adaptor.pixelBufferPool else { return nil }
        var pixelBuffer: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pixelBuffer)
        guard let buffer = pixelBuffer else { return nil }

        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        let bounds = CGRect(x: 0, y: 0, width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer),
            width: Int(bounds.width),
            height: Int(bounds.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        )
        context?.draw(picture, in: bounds)
        return buffer
    }
}
