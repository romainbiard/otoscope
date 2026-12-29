import Foundation
import Testing
@testable import Otoscope

struct AppSettingsStoreTests {
    @Test func remembersSettings() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = AppSettingsStore(defaults: defaults)
        #expect(store.load() == AppSettings())

        let settings = try #require(AppSettings(networkPrefix: "Camera-", copiesToPhotos: false))
        store.save(settings)
        #expect(store.load() == settings)
    }
}
