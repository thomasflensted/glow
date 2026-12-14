import Testing
@testable import GlowCore

struct RoomSummaryTests {
    @Test func aRoomWithAllLightsOffIsOff() {
        let summary = RoomSummary(lights: [.fixture(isOn: false), .fixture(isOn: false)])
        #expect(!summary.isOn)
        #expect(summary.brightness == 0)
        #expect(summary.status == "Off")
    }

    @Test func brightnessIsTheAverageOfTheLightsThatAreOn() {
        let summary = RoomSummary(lights: [.fixture(brightness: 40), .fixture(brightness: 80), .fixture(isOn: false, brightness: 10)])
        #expect(summary.brightness == 60)
    }

    @Test func aLightWithoutDimmingCountsAsFullBrightness() {
        #expect(RoomSummary(lights: [.fixture(brightness: nil), .fixture(brightness: 50)]).brightness == 75)
    }

    @Test(arguments: [
        ([true, false, true], "2 of 3 on"),
        ([true, true], "All on"),
        ([true], "On"),
    ])
    func statusCountsTheLightsThatAreOn(states: [Bool], expected: String) {
        #expect(RoomSummary(lights: states.map { .fixture(isOn: $0) }).status == expected)
    }

    @Test func theRoomColorFollowsColorBulbsBeforeWhiteOnes() {
        let white = Light.fixture(color: .temperature(mirek: 300), supportsColor: false, mirekRange: .standard)
        let color = Light.fixture(color: .xy(XY(x: 0.6, y: 0.3)), mirekRange: .standard)
        #expect(RoomSummary(lights: [white, color]).referenceColor == .xy(XY(x: 0.6, y: 0.3)))
    }

    @Test func theRoomColorPrefersLightsThatAreOn() {
        let off = Light.fixture(isOn: false, color: .xy(XY(x: 0.6, y: 0.3)))
        let on = Light.fixture(color: .temperature(mirek: 300), mirekRange: .standard)
        #expect(RoomSummary(lights: [off, on]).referenceColor == .temperature(mirek: 300))
    }

    @Test func colorIsTheBlendOfTheLightsThatAreOn() {
        let red = XY(x: 0.7006, y: 0.2993)
        let summary = RoomSummary(lights: [.fixture(color: .xy(red)), .fixture(isOn: false, color: .temperature(mirek: 153))])
        #expect(summary.color == ColorMath.rgb(red))
        #expect(RoomSummary(lights: [.fixture(isOn: false)]).color == nil)
    }
}

struct RoomTests {
    @Test func onlyRoomsWithSeveralLightsOpen() {
        #expect(Room(id: "r", name: "Hall", archetype: "hallway", groupID: nil, lightIDs: ["a", "b"], scenes: []).opensToShowLights)
        #expect(!Room(id: "r", name: "Hall", archetype: "hallway", groupID: nil, lightIDs: ["a"], scenes: []).opensToShowLights)
    }
}
