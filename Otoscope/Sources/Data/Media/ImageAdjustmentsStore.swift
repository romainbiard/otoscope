import Foundation

/// Persists orientation in the user defaults. Zoom always starts over.
struct ImageAdjustmentsStore: ImageAdjustmentsStoring {
    private enum Key {
        static let quarterTurns = "quarterTurns"
        static let isMirrored = "mirrored"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> ImageAdjustments {
        ImageAdjustments(
            quarterTurns: defaults.integer(forKey: Key.quarterTurns),
            isMirrored: defaults.bool(forKey: Key.isMirrored)
        )
    }

    func save(_ adjustments: ImageAdjustments) {
        defaults.set(adjustments.quarterTurns, forKey: Key.quarterTurns)
        defaults.set(adjustments.isMirrored, forKey: Key.isMirrored)
    }
}
