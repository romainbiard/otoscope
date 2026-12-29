enum WiFiJoinError: Error, Equatable {
    case denied
    /// `code` is the last system error, useful in bug reports.
    case networkNotFound(code: Int)
}

/// Joins the open Wi-Fi network broadcast by the camera.
protocol WiFiJoining: Sendable {
    /// Beginning of the network name, as shown to the user.
    var networkPrefix: String { get }

    func join() async throws(WiFiJoinError)
}
