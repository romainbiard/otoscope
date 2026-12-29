import Foundation

/// What the user can change to reach their camera.
struct CameraSettings: Equatable, Sendable {
    static let defaultNetworkPrefix = "Enjoy-"

    /// Beginning of the name of the camera's Wi-Fi network.
    private(set) var networkPrefix = defaultNetworkPrefix

    init() {}

    /// Fails unless iOS can look for a network with this prefix.
    init?(networkPrefix: String) {
        let prefix = networkPrefix.trimmingCharacters(in: .whitespacesAndNewlines)
        // iOS wants 3 characters or more, and network names are limited to 32 bytes.
        guard prefix.count >= 3, prefix.utf8.count <= 32 else { return nil }
        self.networkPrefix = prefix
    }
}
