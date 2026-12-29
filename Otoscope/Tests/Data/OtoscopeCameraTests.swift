import UIKit
import Testing
@testable import Otoscope

/// Exercises the real network code against a simulated camera.
@MainActor
@Suite(.timeLimit(.minutes(1)))
struct OtoscopeCameraTests {
    @MainActor
    private final class Recorder {
        var states: [StreamState] = []
        var frames: [VideoFrame] = []
        var battery: BatteryStatus?

        func record(_ event: CameraEvent) {
            switch event {
            case .stateChanged(let state): states.append(state)
            case .frame(let frame): frames.append(frame)
            case .battery(let status): battery = status
            }
        }
    }

    private func wait(until condition: () -> Bool) async throws {
        while !condition() { try await Task.sleep(for: .milliseconds(20)) }
    }

    @Test func streamsLosesAndRecoversTheSignal() async throws {
        let sample = VideoFrame.sample(width: 640, height: 480)
        let simulator = try CameraSimulator(jpeg: sample.jpeg)
        defer { simulator.stop() }
        let camera = OtoscopeCamera(endpoint: try await simulator.start())
        let recorder = Recorder()
        camera.onEvent = recorder.record

        camera.start()
        try await wait { recorder.frames.count >= 2 && recorder.battery != nil }
        #expect(recorder.states == [.connecting, .live])
        #expect(recorder.frames.first?.jpeg == sample.jpeg)
        #expect(recorder.battery == BatteryStatus(percent: 80, millivolts: 4_000))

        simulator.setMuted(true)
        try await wait { recorder.states.last == .lost }
        recorder.battery = nil

        simulator.setMuted(false)
        try await wait { recorder.states.last == .live && recorder.battery != nil }
        #expect(recorder.states == [.connecting, .live, .lost, .live])

        camera.stop()
        #expect(!camera.isRunning)
        try await wait { simulator.commands.last == CameraProtocol.stopStream }
    }

    @Test func canBeRestarted() async throws {
        let simulator = try CameraSimulator(jpeg: VideoFrame.sample(width: 640, height: 480).jpeg)
        defer { simulator.stop() }
        let camera = OtoscopeCamera(endpoint: try await simulator.start())
        let recorder = Recorder()
        camera.onEvent = recorder.record

        camera.start()
        try await wait { recorder.states.last == .live }
        camera.start()
        #expect(recorder.states.last == .connecting)
        try await wait { recorder.states.last == .live }
        camera.stop()
    }
}
