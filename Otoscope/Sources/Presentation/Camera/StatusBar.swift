import SwiftUI

/// Stream state, recording indicator, battery level and access to the settings.
struct StatusBar: View {
    let viewModel: CameraViewModel
    let showSettings: () -> Void

    var body: some View {
        HStack {
            streamStatus
            Spacer()
            if viewModel.isRecording {
                Label("REC", systemImage: "circle.fill").font(.caption.bold()).foregroundStyle(.red)
            }
            if let battery = viewModel.battery { BatteryBadge(battery: battery) }
            Button("Settings", systemImage: "gearshape", action: showSettings).buttonStyle(RoundIconButtonStyle())
        }
    }

    private var streamStatus: some View {
        HStack {
            Label(title, systemImage: "circle.fill").foregroundStyle(color)
            if viewModel.adjustments.isZoomed {
                Text(verbatim: "×\(zoom)").foregroundStyle(.white)
            }
        }
        .font(.caption)
        .pill()
    }

    private var zoom: String {
        Double(viewModel.adjustments.zoom).formatted(.number.precision(.fractionLength(1)))
    }

    private var title: LocalizedStringKey {
        switch viewModel.streamState {
        case .connecting: "Connecting…"
        case .live: "Live · \(viewModel.framesPerSecond) fps"
        case .lost: "Signal lost"
        }
    }

    private var color: Color {
        switch viewModel.streamState {
        case .connecting: .orange
        case .live: .green
        case .lost: .red
        }
    }
}
