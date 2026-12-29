import Foundation

/// Streams video and battery level from the otoscope over its own Wi-Fi network.
@MainActor
final class OtoscopeCamera: Camera {
    private static let heartbeatInterval: Duration = .milliseconds(600)
    private static let failureRetryDelay: Duration = .seconds(1)
    private static let batteryRefreshInterval: TimeInterval = 10

    var onEvent: ((CameraEvent) -> Void)?
    var isRunning: Bool { heartbeat != nil }

    private let endpoint: CameraEndpoint
    private var monitor = StreamMonitor()
    private var heartbeat: Task<Void, Never>?
    private var video: UDPChannel?
    private var control: UDPChannel?

    private var battery: BatteryStatus?
    private var lastBatteryRequest = Date.distantPast
    private var controlSequence: UInt16 = 0

    init(endpoint: CameraEndpoint = CameraEndpoint()) {
        self.endpoint = endpoint
    }

    func start() {
        stop()
        monitor = StreamMonitor()
        onEvent?(.stateChanged(monitor.state))
        openVideo()
        heartbeat = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.heartbeatInterval)
                guard !Task.isCancelled else { return }
                self?.beat()
            }
        }
    }

    func stop() {
        heartbeat?.cancel()
        heartbeat = nil
        closeControl()
        video?.close(sending: CameraProtocol.stopStream)
        video = nil
    }

    private func beat() {
        video?.send(CameraProtocol.startStream)

        let previousState = monitor.state
        let needsReconnection = monitor.needsReconnection(at: .now)
        if monitor.state != previousState {
            closeControl()
            onEvent?(.stateChanged(monitor.state))
        }
        if needsReconnection { openVideo() }
        requestBatteryIfNeeded()
    }
}

// MARK: - Video

private extension OtoscopeCamera {
    func openVideo() {
        video?.close(sending: CameraProtocol.stopStream)
        let channel = UDPChannel(host: endpoint.host, port: endpoint.videoPort, interface: endpoint.interface)
        video = channel
        monitor.connectionOpened(at: .now)
        channel.open()
        channel.send(CameraProtocol.startStream)
        Task { await receiveVideo(from: channel) }
    }

    /// Decodes pictures off the main actor.
    nonisolated func receiveVideo(from channel: UDPChannel) async {
        var assembler = FrameAssembler()
        var wasPathLost = false

        for await event in channel.events {
            switch event {
            case .datagram(let datagram):
                guard let jpeg = assembler.feed(datagram), let frame = VideoFrame(jpeg: jpeg) else { continue }
                await publish(frame, from: channel)
            case .pathChanged(isSatisfied: false):
                wasPathLost = true
            case .pathChanged(isSatisfied: true):
                // A connection opened before the iPhone switched networks never recovers: replace it.
                if wasPathLost { await reopenVideo(replacing: channel) }
            case .failed:
                try? await Task.sleep(for: Self.failureRetryDelay)
                await reopenVideo(replacing: channel)
            }
        }
    }

    func reopenVideo(replacing channel: UDPChannel) {
        guard video === channel else { return }
        openVideo()
    }

    func publish(_ frame: VideoFrame, from channel: UDPChannel) {
        guard video === channel else { return }
        let wasLive = monitor.state == .live
        monitor.frameReceived(at: .now)
        if !wasLive { onEvent?(.stateChanged(.live)) }
        onEvent?(.frame(frame))
    }
}

// MARK: - Battery

private extension OtoscopeCamera {
    /// Asks on every beat until the first reply, then at a slower pace.
    func requestBatteryIfNeeded() {
        let isStale = Date.now.timeIntervalSince(lastBatteryRequest) > Self.batteryRefreshInterval
        guard monitor.state == .live, battery == nil || isStale else { return }

        lastBatteryRequest = .now
        controlSequence &+= 1
        openedControl().send(CameraProtocol.statusRequest(sequence: controlSequence))
    }

    func openedControl() -> UDPChannel {
        if let control { return control }
        let channel = UDPChannel(host: endpoint.host, port: endpoint.controlPort, interface: endpoint.interface)
        control = channel
        channel.open()
        Task { await receiveBattery(from: channel) }
        return channel
    }

    nonisolated func receiveBattery(from channel: UDPChannel) async {
        for await case .datagram(let reply) in channel.events {
            guard let status = CameraProtocol.parseBattery(fromStatusReply: reply) else { continue }
            await publish(status, from: channel)
        }
    }

    func publish(_ status: BatteryStatus, from channel: UDPChannel) {
        guard control === channel, status != battery else { return }
        battery = status
        onEvent?(.battery(status))
    }

    func closeControl() {
        control?.close()
        control = nil
        battery = nil
    }
}
