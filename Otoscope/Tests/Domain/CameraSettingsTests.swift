import Testing
@testable import Otoscope

struct CameraSettingsTests {
    @Test func looksForEnjoyNetworksByDefault() {
        #expect(CameraSettings().networkPrefix == "Enjoy-")
    }

    @Test func trimsSpaces() {
        #expect(CameraSettings(networkPrefix: " Camera- \n")?.networkPrefix == "Camera-")
    }

    @Test(arguments: ["", "  ", "ab", "ab ", String(repeating: "x", count: 33), String(repeating: "é", count: 17)])
    func rejectsPrefixesThatIOSCannotUse(prefix: String) {
        #expect(CameraSettings(networkPrefix: prefix) == nil)
    }
}
