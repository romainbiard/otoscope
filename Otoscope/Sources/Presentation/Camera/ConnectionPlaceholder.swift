import SwiftUI

/// Shown instead of the picture while there is none, with a way to join the camera's Wi-Fi.
struct ConnectionPlaceholder: View {
    let viewModel: CameraViewModel

    var body: some View {
        VStack(spacing: 12) {
            ProgressView().tint(.white)
            Text(message).multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.7))
            if isJoinButtonVisible {
                Button("Connect to \(networkPrefix)…") { Task { await viewModel.joinWiFi() } }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
            }
        }
        .padding(.horizontal)
    }

    private var networkPrefix: String { viewModel.settings.networkPrefix }

    private var message: LocalizedStringKey {
        switch viewModel.wifiStatus {
        case .joining:
            "Joining the \(networkPrefix)… Wi-Fi network"
        case .failed(.denied):
            "Wi-Fi connection declined.\nThe app needs it to reach the otoscope."
        case .failed(.networkNotFound(let code)):
            "No \(networkPrefix)… network found (error \(code)).\nTurn on the otoscope and try again."
        case .idle where viewModel.streamState == .lost:
            "Signal lost, reconnecting…\nCheck that the otoscope is on."
        case .idle:
            "Turn on the otoscope:\nthe app joins its Wi-Fi by itself."
        }
    }

    private var isJoinButtonVisible: Bool {
        switch viewModel.wifiStatus {
        case .idle: viewModel.streamState == .lost
        case .joining: false
        case .failed: true
        }
    }
}
