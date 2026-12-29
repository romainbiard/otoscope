import Foundation

/// Persists settings in the user defaults.
struct CameraSettingsStore: CameraSettingsStoring {
    private static let networkPrefixKey = "networkPrefix"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> CameraSettings {
        defaults.string(forKey: Self.networkPrefixKey).flatMap(CameraSettings.init(networkPrefix:)) ?? CameraSettings()
    }

    func save(_ settings: CameraSettings) {
        defaults.set(settings.networkPrefix, forKey: Self.networkPrefixKey)
    }
}
