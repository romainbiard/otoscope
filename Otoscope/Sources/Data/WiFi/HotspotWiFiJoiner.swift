import NetworkExtension

/// Joins the camera's network by name prefix, since iOS does not let apps scan for networks.
struct HotspotWiFiJoiner: WiFiJoining {
    private static let prefixes = ["Enjoy-", "Enjoy_"]
    private static let attempts = 3
    private static let retryDelay: Duration = .seconds(2)

    var networkPrefix: String { Self.prefixes[0] }

    func join() async throws(WiFiJoinError) {
        var lastErrorCode = 0
        for attempt in 0..<Self.attempts {
            // The network can take a few seconds to show up after the camera is turned on.
            if attempt > 0 { try? await Task.sleep(for: Self.retryDelay) }

            for prefix in Self.prefixes {
                switch await apply(prefix: prefix) {
                case nil, .alreadyAssociated: return
                case .userDenied: throw .denied
                case .some(let error): lastErrorCode = error.rawValue
                }
            }
        }
        throw .networkNotFound(code: lastErrorCode)
    }

    private func apply(prefix: String) async -> NEHotspotConfigurationError? {
        let configuration = NEHotspotConfiguration(ssidPrefix: prefix)
        configuration.joinOnce = false
        do {
            try await NEHotspotConfigurationManager.shared.apply(configuration)
            return nil
        } catch {
            return NEHotspotConfigurationError(rawValue: (error as NSError).code) ?? .unknown
        }
    }
}
