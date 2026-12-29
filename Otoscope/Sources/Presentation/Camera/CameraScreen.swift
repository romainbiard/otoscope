import SwiftUI

struct CameraScreen: View {
    let viewModel: CameraViewModel
    let captures: any CaptureRepository

    @Environment(\.scenePhase) private var scenePhase
    @State private var isGalleryPresented = false
    @State private var areSettingsPresented = false
    @State private var isFlashing = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            preview
            Color.white.opacity(isFlashing ? 0.8 : 0).ignoresSafeArea().allowsHitTesting(false)

            VStack {
                StatusBar(viewModel: viewModel, showSettings: { areSettingsPresented = true }).padding()
                Spacer()
                if let notice = viewModel.notice {
                    Text(notice.message).font(.footnote).pill()
                }
                CameraControls(viewModel: viewModel, showGallery: { isGalleryPresented = true }, takePhoto: takePhoto)
                    .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $isGalleryPresented) { GalleryScreen(repository: captures) }
        .sheet(isPresented: $areSettingsPresented) {
            SettingsScreen(settings: viewModel.settings) { settings in Task { await viewModel.update(settings) } }
        }
        .task { await viewModel.start() }
        // Keeps the screen on during an examination.
        .onChange(of: viewModel.streamState, initial: true) { _, state in
            UIApplication.shared.isIdleTimerDisabled = state == .live
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: viewModel.resume()
            case .background: viewModel.suspend()
            // System alerts, such as the one asking to join the Wi-Fi, must not interrupt the stream.
            default: break
            }
        }
    }

    @ViewBuilder private var preview: some View {
        if let image = viewModel.frame?.image {
            LivePreview(image: image, zoom: viewModel.adjustments.zoom, setZoom: viewModel.setZoom)
        } else {
            ConnectionPlaceholder(viewModel: viewModel)
        }
    }

    private func takePhoto() {
        withAnimation(.easeOut(duration: 0.15)) { isFlashing = true }
        withAnimation(.easeIn(duration: 0.3).delay(0.1)) { isFlashing = false }
        Task { await viewModel.takePhoto() }
    }
}

private extension CameraViewModel.Notice {
    var message: LocalizedStringKey {
        switch self {
        case .photoSaved: "Photo saved"
        case .videoSaved: "Video saved"
        case .savedToGalleryOnly: "Saved in the gallery (no access to Photos)"
        case .saveFailed: "Could not save"
        }
    }
}
