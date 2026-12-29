import Foundation
import Testing
@testable import Otoscope

struct CameraSettingsStoreTests {
    @Test func remembersSettings() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CameraSettingsStore(defaults: defaults)
        #expect(store.load() == CameraSettings())

        let settings = try #require(CameraSettings(networkPrefix: "Camera-"))
        store.save(settings)
        #expect(store.load() == settings)
    }
}
