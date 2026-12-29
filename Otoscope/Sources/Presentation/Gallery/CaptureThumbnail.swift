import AVFoundation
import SwiftUI

struct CaptureThumbnail: View {
    let capture: Capture

    @State private var image: UIImage?

    var body: some View {
        Color.black
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let image { Image(uiImage: image).resizable().scaledToFill() }
            }
            .overlay(alignment: .bottomLeading) {
                if capture.kind == .video {
                    Image(systemName: "video.fill").font(.caption).foregroundStyle(.white).padding(4)
                }
            }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(capture.kind == .video ? "Video" : "Photo")
            .accessibilityValue(Text(capture.date, format: .dateTime))
            .task { image = await Self.loadImage(for: capture) }
    }

    private static func loadImage(for capture: Capture) async -> UIImage? {
        let size = CGSize(width: 300, height: 300)
        switch capture.kind {
        case .photo:
            return await UIImage(contentsOfFile: capture.url.path)?.byPreparingThumbnail(ofSize: size)
        case .video:
            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: capture.url))
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = size
            return (try? await generator.image(at: .zero).image).map(UIImage.init(cgImage:))
        }
    }
}
