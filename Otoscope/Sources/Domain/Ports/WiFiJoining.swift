enum WiFiJoinError: Error, Equatable {
    case denied
    /// `code` is the last system error, useful in bug reports.
    case networkNotFound(code: Int)
}

/// Joins the open Wi-Fi network broadcast by the camera.
protocol WiFiJoining: Sendable {
    /// Joins a network whose name starts with `networkPrefix`.
    func join(networkPrefix: String) async throws(WiFiJoinError)
}
