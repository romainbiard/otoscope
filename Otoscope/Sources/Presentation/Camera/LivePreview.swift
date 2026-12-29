import SwiftUI

/// The live picture. Pinch to zoom, double-tap to reset.
struct LivePreview: View {
    let image: UIImage
    let zoom: CGFloat
    let setZoom: (CGFloat) -> Void

    @State private var zoomAtGestureStart: CGFloat?

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .ignoresSafeArea(edges: .horizontal)
            .gesture(pinch)
            .onTapGesture(count: 2) { setZoom(ImageAdjustments.zoomRange.lowerBound) }
            .accessibilityLabel("Live picture")
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = zoomAtGestureStart ?? zoom
                zoomAtGestureStart = start
                setZoom(start * value.magnification)
            }
            .onEnded { _ in zoomAtGestureStart = nil }
    }
}
