import SwiftUI

struct BatteryBadge: View {
    let battery: BatteryStatus

    var body: some View {
        Label(level, systemImage: symbol)
            .font(.caption)
            .monospacedDigit()
            .foregroundStyle(battery.isLow ? .red : .white)
            .pill()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Otoscope battery: \(level)")
    }

    private var level: String { (Double(battery.percent) / 100).formatted(.percent) }

    private var symbol: String {
        switch battery.percent {
        case ..<13: "battery.0percent"
        case ..<38: "battery.25percent"
        case ..<63: "battery.50percent"
        case ..<88: "battery.75percent"
        default: "battery.100percent"
        }
    }
}
