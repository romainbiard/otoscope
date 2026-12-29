import Foundation

/// What the user can change in the settings screen.
struct AppSettings: Equatable, Sendable {
    static let defaultNetworkPrefix = "Enjoy-"

    /// Beginning of the name of the camera's Wi-Fi network.
    private(set) var networkPrefix = defaultNetworkPrefix
    /// Whether captures also go to the photo library, on top of the gallery of the app.
    private(set) var copiesToPhotos = true

    init() {}

    /// Fails unless iOS can look for a network with this prefix.
    init?(networkPrefix: String, copiesToPhotos: Bool = true) {
        let prefix = networkPrefix.trimmingCharacters(in: .whitespacesAndNewlines)
        // iOS wants 3 characters or more, and network names are limited to 32 bytes.
        guard prefix.count >= 3, prefix.utf8.count <= 32 else { return nil }
        self.networkPrefix = prefix
        self.copiesToPhotos = copiesToPhotos
    }
}
