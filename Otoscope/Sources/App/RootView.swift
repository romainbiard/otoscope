import SwiftUI

/// Shows the splash on top of the camera screen, so the stream is already connecting behind it.
struct RootView: View {
    let viewModel: CameraViewModel
    let captures: any CaptureRepository

    @State private var isSplashVisible = true

    var body: some View {
        CameraScreen(viewModel: viewModel, captures: captures)
            .overlay {
                if isSplashVisible { SplashView().transition(.opacity) }
            }
            .preferredColorScheme(.dark)
            .task {
                try? await Task.sleep(for: .seconds(1.2))
                withAnimation(.easeOut(duration: 0.5)) { isSplashVisible = false }
            }
    }
}
