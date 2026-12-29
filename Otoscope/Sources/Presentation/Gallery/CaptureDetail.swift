import AVKit
import SwiftUI

struct CaptureDetail: View {
    let capture: Capture
    let delete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    ShareLink(item: capture.url)
                    Spacer()
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        delete()
                        dismiss()
                    }
                }
            }
    }

    @ViewBuilder private var content: some View {
        switch capture.kind {
        case .photo:
            if let image = UIImage(contentsOfFile: capture.url.path) {
                Image(uiImage: image).resizable().scaledToFit()
            }
        case .video:
            VideoPlayer(player: player).onAppear { player = player ?? AVPlayer(url: capture.url) }
        }
    }
}
