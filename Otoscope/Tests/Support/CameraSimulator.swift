import Foundation
import Network
@testable import Otoscope

/// Speaks the camera's protocol on the local machine, to test the real network code.
final class CameraSimulator: @unchecked Sendable {
    private let queue = DispatchQueue(label: "camera.simulator")
    private let video: NWListener
    private let control: NWListener
    private let jpeg: Data

    // Only accessed on `queue`.
    private var frameNumber: UInt8 = 0
    private var isMuted = false
    private var receivedCommands: [Data] = []

    init(jpeg: Data) throws {
        self.jpeg = jpeg
        video = try NWListener(using: .udp)
        control = try NWListener(using: .udp)
    }

    var commands: [Data] { queue.sync { receivedCommands } }

    /// A muted camera ignores commands, as if it were out of range.
    func setMuted(_ isMuted: Bool) { queue.sync { self.isMuted = isMuted } }

    func start() async throws -> CameraEndpoint {
        listen(on: video) { [unowned self] command, connection in
            receivedCommands.append(command)
            if command == CameraProtocol.startStream { sendFrame(over: connection) }
        }
        listen(on: control) { command, connection in
            var reply = [UInt8](command) + [UInt8](repeating: 0, count: 64)
            reply[8] = 0xA0
            reply[9] = 0x0F
            reply[16] = 80
            connection.send(content: Data(reply), completion: .contentProcessed { _ in })
        }
        while video.port?.rawValue ?? 0 == 0 || control.port?.rawValue ?? 0 == 0 {
            try await Task.sleep(for: .milliseconds(10))
        }
        return CameraEndpoint(
            host: "127.0.0.1",
            videoPort: video.port!.rawValue,
            controlPort: control.port!.rawValue,
            interface: nil
        )
    }

    func stop() {
        video.cancel()
        control.cancel()
    }

    private func listen(on listener: NWListener, answer: @escaping (Data, NWConnection) -> Void) {
        listener.newConnectionHandler = { [weak self] connection in
            guard let self else { return }
            connection.start(queue: queue)
            receive(from: connection, answer: answer)
        }
        listener.start(queue: queue)
    }

    private func receive(from connection: NWConnection, answer: @escaping (Data, NWConnection) -> Void) {
        connection.receiveMessage { [weak self] data, _, _, error in
            guard let self else { return }
            if let data, !isMuted { answer(data, connection) }
            if error == nil { receive(from: connection, answer: answer) }
        }
    }

    private func sendFrame(over connection: NWConnection) {
        frameNumber &+= 1
        let size = 1_436
        let count = (jpeg.count + size - 1) / size
        for index in 0..<count {
            let body = jpeg.dropFirst(index * size).prefix(size)
            var header = [UInt8](repeating: 0, count: 24)
            header[0] = 0x66
            header[1] = index == 0 ? 1 : index == count - 1 ? 2 : 3
            header[3] = frameNumber
            header[12] = UInt8(index & 0xFF)
            header[13] = UInt8(index >> 8)
            header[14] = UInt8(body.count & 0xFF)
            header[15] = UInt8(body.count >> 8)
            connection.send(content: Data(header) + body, completion: .contentProcessed { _ in })
        }
    }
}
