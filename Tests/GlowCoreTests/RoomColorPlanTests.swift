import Testing
@testable import GlowCore

struct RoomColorPlanTests {
    let colorBulb = Light.fixture(id: "c", mirekRange: .standard)
    let whiteBulb = Light.fixture(id: "w", supportsColor: false, mirekRange: .standard)

    @Test func aHueGoesToTheGroupAndWhiteBulbsGetTheirOwnWarmth() {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [colorBulb, whiteBulb])
        #expect(plan.shared == LightChange.color(ColorMath.xy(hue: 0.6)).patch)
        #expect(plan.individual == ["w": LightChange.temperature(mirek: 154).patch])
    }

    @Test func aWhiteSuitsEveryBulbSoTheGroupGetsItAll() {
        let plan = RoomColorPlan(choice: .white(mirek: 300), lights: [colorBulb, whiteBulb])
        #expect(plan.shared == LightChange.temperature(mirek: 300).patch)
        #expect(plan.individual.isEmpty)
    }

    @Test func eachLightGetsItsOwnPatchOrTheSharedOne() {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [colorBulb, whiteBulb])
        #expect(plan.patch(for: "w") == LightChange.temperature(mirek: 154).patch)
        #expect(plan.patch(for: "c") == plan.shared)
    }

    @Test func theSharedColorGoesToTheGroupThenWhiteBulbsGetTheirOwn() throws {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [whiteBulb, colorBulb])
        let shared = try #require(plan.shared)
        #expect(plan.commands(group: "g") == [
            BridgeCommand(patch: shared, target: .group("g")),
            BridgeCommand(patch: LightChange.temperature(mirek: 154).patch, target: .light("w")),
        ])
    }

    @Test func withoutAGroupEachLightGetsItsOwnCommand() throws {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [whiteBulb, colorBulb])
        let shared = try #require(plan.shared)
        #expect(plan.commands(group: nil) == [
            BridgeCommand(patch: shared, target: .light("c")),
            BridgeCommand(patch: LightChange.temperature(mirek: 154).patch, target: .light("w")),
        ])
    }

    @Test func lightsThatCantTakeTheColorGetNoCommand() {
        let plug = Light.fixture(id: "p", supportsColor: false)
        #expect(RoomColorPlan(choice: .hue(0.6), lights: [plug]).commands(group: "g").isEmpty)
    }
}
