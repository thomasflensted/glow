import Testing
@testable import GlowCore

struct BridgeCommandTests {
    let patch = LightChange.power(true).patch

    @Test func aGroupReachesAllItsLightsInOneCommand() {
        #expect(BridgeCommand.sending(patch, toGroup: "g", orLights: ["a", "b"]) == [
            BridgeCommand(patch: patch, target: .group("g")),
        ])
    }

    @Test func withoutAGroupEachLightGetsItsOwnCommand() {
        #expect(BridgeCommand.sending(patch, toGroup: nil, orLights: ["a", "b"]) == [
            BridgeCommand(patch: patch, target: .light("a")),
            BridgeCommand(patch: patch, target: .light("b")),
        ])
    }
}
