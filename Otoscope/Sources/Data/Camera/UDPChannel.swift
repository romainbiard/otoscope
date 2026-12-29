import Foundation
import Network

/// A UDP connection exposed as a stream of events.
final class UDPChannel: Sendable {
    enum Event: Sendable {
        case datagram(Data)
        case pathChanged(isSatisfied: Bool)
        case failed
    }

    /// Ends when the channel is closed. Supports a single consumer.
    let events: AsyncStream<Event>

    private let connection: NWConnection
    private let continuation: AsyncStream<Event>.Continuation

    init(host: String, port: UInt16, interface: NWInterface.InterfaceType?) {
        let parameters = NWParameters.udp
        if let interface { parameters.requiredInterfaceType = interface }
        connection = NWConnection(host: .init(host), port: .init(integerLiteral: port), using: parameters)
        (events, continuation) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1024))
    }

    func open() {
        connection.stateUpdateHandler = { [continuation] state in
            if case .failed = state { continuation.yield(.failed) }
        }
        connection.pathUpdateHandler = { [continuation] path in
            continuation.yield(.pathChanged(isSatisfied: path.status == .satisfied))
        }
        connection.start(queue: DispatchQueue(label: "otoscope.udp"))
        receiveNext()
    }

    func send(_ data: Data) {
        connection.send(content: data, completion: .contentProcessed { _ in })
    }

    /// Closes the channel, after delivering `farewell` if the connection is usable.
    func close(sending farewell: Data? = nil) {
        continuation.finish()
        guard let farewell, connection.state == .ready else { return connection.cancel() }
        connection.send(content: farewell, completion: .contentProcessed { [connection] _ in connection.cancel() })
    }

    private func receiveNext() {
        connection.receiveMessage { [weak self] data, _, _, error in
            guard let self else { return }
            if let data { continuation.yield(.datagram(data)) }
            if error == nil { receiveNext() }
        }
    }
}
