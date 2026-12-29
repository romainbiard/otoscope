import SwiftUI

struct CameraControls: View {
    let viewModel: CameraViewModel
    let showGallery: () -> Void
    let takePhoto: () -> Void

    var body: some View {
        HStack(spacing: 28) {
            Button("Gallery", systemImage: "photo.on.rectangle", action: showGallery)
            Button("Rotate", systemImage: "rotate.right", action: viewModel.rotate)
                .disabled(!viewModel.canChangeOrientation)
            Button("Take a photo", action: takePhoto)
                .buttonStyle(ShutterButtonStyle())
                .disabled(!viewModel.canTakePhoto)
            Button(viewModel.isRecording ? "Stop recording" : "Record a video") {
                Task { await viewModel.toggleRecording() }
            }
            .buttonStyle(RecordButtonStyle(isRecording: viewModel.isRecording))
            .disabled(!viewModel.canToggleRecording)
            Button("Mirror", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right",
                   action: viewModel.toggleMirror)
                .disabled(!viewModel.canChangeOrientation)
        }
        .buttonStyle(RoundIconButtonStyle())
    }
}

private struct ShutterButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Circle()
            .fill(.white)
            .overlay { Circle().stroke(.black.opacity(0.2), lineWidth: 3).padding(4) }
            .frame(width: 70, height: 70)
            .accessibilityRepresentation { configuration.label }
            .dimmed(isPressed: configuration.isPressed)
    }
}

private struct RecordButtonStyle: ButtonStyle {
    let isRecording: Bool

    func makeBody(configuration: Configuration) -> some View {
        let side: CGFloat = isRecording ? 28 : 50
        ZStack {
            Circle().stroke(.white, lineWidth: 4)
            RoundedRectangle(cornerRadius: isRecording ? 6 : 25).fill(.red).frame(width: side, height: side)
        }
        .frame(width: 70, height: 70)
        .contentShape(Circle())
        .accessibilityRepresentation { configuration.label }
        .dimmed(isPressed: configuration.isPressed)
    }
}
