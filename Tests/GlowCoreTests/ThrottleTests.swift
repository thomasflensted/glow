import Testing
@testable import GlowCore

@MainActor
struct ThrottleTests {
    @Test func theFirstChangeGoesOutAtOnceAndLaterOnesAreMerged() async throws {
        let throttle = Throttle()
        var sent: [StatePatch] = []
        let record: @MainActor (StatePatch) async -> Void = { sent.append($0) }

        throttle.submit(StatePatch(isOn: true), to: .light("a"), send: record)
        try await Task.sleep(for: .milliseconds(20))
        throttle.submit(StatePatch(brightness: 30), to: .light("a"), send: record)
        throttle.submit(StatePatch(brightness: 60), to: .light("a"), send: record)
        #expect(sent == [StatePatch(isOn: true)])

        try await Task.sleep(for: .milliseconds(200))
        #expect(sent == [StatePatch(isOn: true), StatePatch(brightness: 60)])
    }

    @Test func targetsAreThrottledIndependently() async throws {
        let throttle = Throttle()
        var sent: [StatePatch] = []
        let record: @MainActor (StatePatch) async -> Void = { sent.append($0) }

        throttle.submit(StatePatch(isOn: true), to: .light("a"), send: record)
        throttle.submit(StatePatch(isOn: false), to: .light("b"), send: record)
        try await Task.sleep(for: .milliseconds(20))
        #expect(sent.count == 2)
    }
}
