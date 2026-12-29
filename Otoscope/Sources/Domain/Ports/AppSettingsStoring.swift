/// Remembers the user's settings.
protocol AppSettingsStoring {
    func load() -> AppSettings
    func save(_ settings: AppSettings)
}
