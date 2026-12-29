import Foundation
import Testing
@testable import Otoscope

struct ImageAdjustmentsStoreTests {
    @Test func remembersOrientationButNotZoom() throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        var adjustments = ImageAdjustments(quarterTurns: 3, isMirrored: true)
        adjustments.setZoom(2)
        ImageAdjustmentsStore(defaults: defaults).save(adjustments)

        #expect(ImageAdjustmentsStore(defaults: defaults).load() == ImageAdjustments(quarterTurns: 3, isMirrored: true))
    }
}
