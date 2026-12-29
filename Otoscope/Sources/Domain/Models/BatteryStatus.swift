struct BatteryStatus: Equatable, Sendable {
    let percent: Int
    let millivolts: Int

    var isLow: Bool { percent <= 20 }
}
