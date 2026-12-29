import UIKit

/// A picture along with its JPEG encoding, so untouched frames are saved without re-encoding.
struct VideoFrame: Sendable {
    let image: UIImage
    let jpeg: Data

    init(image: UIImage, jpeg: Data) {
        self.image = image
        self.jpeg = jpeg
    }

    init?(jpeg: Data) {
        guard let image = UIImage(data: jpeg) else { return nil }
        self.init(image: image, jpeg: jpeg)
    }
}
