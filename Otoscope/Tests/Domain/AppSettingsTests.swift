import Testing
@testable import Otoscope

struct AppSettingsTests {
    @Test func looksForEnjoyNetworksByDefault() {
        #expect(AppSettings().networkPrefix == "Enjoy-")
    }

    @Test func trimsSpaces() {
        #expect(AppSettings(networkPrefix: " Camera- \n")?.networkPrefix == "Camera-")
    }

    @Test(arguments: ["", "  ", "ab", "ab ", String(repeating: "x", count: 33), String(repeating: "é", count: 17)])
    func rejectsPrefixesThatIOSCannotUse(prefix: String) {
        #expect(AppSettings(networkPrefix: prefix) == nil)
    }
}
