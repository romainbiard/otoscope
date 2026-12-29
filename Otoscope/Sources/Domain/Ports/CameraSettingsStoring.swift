/// Remembers the user's settings.
protocol CameraSettingsStoring {
    func load() -> CameraSettings
    func save(_ settings: CameraSettings)
}
