import SwiftUI

struct GalleryScreen: View {
    let repository: any CaptureRepository

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Gallery")
                .navigationBarTitleDisplayMode(.inline)
                .navigationDestination(for: Capture.self) { capture in
                    CaptureDetail(capture: capture) { repository.delete(capture) }
                }
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                }
        }
    }

    @ViewBuilder private var content: some View {
        if repository.captures.isEmpty {
            ContentUnavailableView(
                "No captures",
                systemImage: "photo.on.rectangle",
                description: Text("Photos and videos taken with the app appear here.")
            )
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 2)], spacing: 2) {
                    ForEach(repository.captures) { capture in
                        NavigationLink(value: capture) { CaptureThumbnail(capture: capture) }
                    }
                }
            }
        }
    }
}
