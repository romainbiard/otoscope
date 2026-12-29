import Foundation

/// Persists settings in the user defaults.
struct AppSettingsStore: AppSettingsStoring {
    private enum Key {
        static let networkPrefix = "networkPrefix"
        static let copiesToPhotos = "copiesToPhotos"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> AppSettings {
        let initial = AppSettings()
        return AppSettings(
            networkPrefix: defaults.string(forKey: Key.networkPrefix) ?? initial.networkPrefix,
            copiesToPhotos: defaults.object(forKey: Key.copiesToPhotos) as? Bool ?? initial.copiesToPhotos
        ) ?? initial
    }

    func save(_ settings: AppSettings) {
        defaults.set(settings.networkPrefix, forKey: Key.networkPrefix)
        defaults.set(settings.copiesToPhotos, forKey: Key.copiesToPhotos)
    }
}
