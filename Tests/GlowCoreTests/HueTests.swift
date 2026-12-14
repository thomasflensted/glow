import Foundation
import Network
import Testing
@testable import GlowCore

struct HomeMappingTests {
    let home: Home

    init() throws {
        let lights: [LightResource] = try decode("""
            [
              {"id": "a", "owner": {"rid": "dev-a", "rtype": "device"}, "on": {"on": true},
               "dimming": {"brightness": 80.0},
               "color": {"xy": {"x": 0.4, "y": 0.4}},
               "color_temperature": {"mirek": 300, "mirek_valid": true,
                                     "mirek_schema": {"mirek_minimum": 153, "mirek_maximum": 500}}},
              {"id": "b", "owner": {"rid": "dev-b", "rtype": "device"}, "on": {"on": false},
               "color": {"xy": {"x": 0.2, "y": 0.1}},
               "color_temperature": {"mirek": null, "mirek_valid": false,
                                     "mirek_schema": {"mirek_minimum": 153, "mirek_maximum": 500}}},
              {"id": "c", "owner": {"rid": "dev-c", "rtype": "device"}, "on": {"on": true}}
            ]
            """)
        let devices: [DeviceResource] = try decode("""
            [
              {"id": "dev-a", "metadata": {"name": "Floor lamp"}, "services": [{"rid": "a", "rtype": "light"}]},
              {"id": "dev-b", "metadata": {"name": "Desk"}, "services": [{"rid": "b", "rtype": "light"}]},
              {"id": "dev-c", "metadata": {"name": "Plug"}, "services": [{"rid": "c", "rtype": "light"}]}
            ]
            """)
        let rooms: [RoomResource] = try decode("""
            [
              {"id": "r2", "metadata": {"name": "Office"}, "children": [{"rid": "dev-b", "rtype": "device"}],
               "services": [{"rid": "g2", "rtype": "grouped_light"}]},
              {"id": "r1", "metadata": {"name": "Living room", "archetype": "living_room"}, "children": [{"rid": "dev-a", "rtype": "device"}],
               "services": [{"rid": "g1", "rtype": "grouped_light"}]},
              {"id": "r3", "metadata": {"name": "Hallway"}, "children": [], "services": []}
            ]
            """)
        let bridgeHomes: [BridgeHomeResource] = try decode("""
            [{"id": "bh", "services": [{"rid": "g-all", "rtype": "grouped_light"}]}]
            """)
        let scenes: [SceneResource] = try decode("""
            [
              {"id": "s1", "metadata": {"name": "Relax"}, "group": {"rid": "r1", "rtype": "room"},
               "status": {"active": "inactive"},
               "actions": [{"target": {"rid": "a", "rtype": "light"}, "action": {"on": {"on": false}}}]},
              {"id": "s2", "metadata": {"name": "Bright"}, "group": {"rid": "r1", "rtype": "room"},
               "status": {"active": "static"},
               "actions": [
                 {"target": {"rid": "a", "rtype": "light"},
                  "action": {"on": {"on": true}, "color_temperature": {"mirek": 250}}},
                 {"target": {"rid": "b", "rtype": "light"},
                  "action": {"on": {"on": true}, "color": {"xy": {"x": 0.2, "y": 0.1}}}},
                 {"target": {"rid": "c", "rtype": "light"}, "action": {"on": {"on": true}}}
               ]},
              {"id": "s3", "metadata": {"name": "Focus"}, "group": {"rid": "r2", "rtype": "room"},
               "status": {"active": "inactive"}, "actions": []}
            ]
            """)
        home = Home(lights: lights, devices: devices, rooms: rooms, bridgeHomes: bridgeHomes, scenes: scenes)
    }

    @Test func roomsListTheirScenesByName() {
        #expect(home.rooms[0].scenes.map(\.name) == ["Bright", "Relax"])
        #expect(home.rooms[1].scenes.map(\.name) == ["Focus"])
    }

    @Test func aSceneKeepsTheColorsOfTheLightsItTurnsOn() {
        #expect(home.rooms[0].scenes[0].colors == [
            .temperature(mirek: 250), .xy(XY(x: 0.2, y: 0.1)), .temperature(mirek: Light.warmWhiteMirek),
        ])
    }

    @Test func aSceneThatTurnsEverythingOffHasNoColor() {
        #expect(home.rooms[0].scenes[1].colors.isEmpty)
        #expect(home.rooms[0].scenes[1].displayColor == nil)
    }

    @Test func aSceneTheBridgeReportsAsShowingIsActive() {
        #expect(home.rooms[0].scenes.map(\.isActive) == [true, false])
    }

    @Test func lightsAreNamedAfterTheirDevice() {
        #expect(home.lights["a"]?.name == "Floor lamp")
    }

    @Test func roomsAreSortedByNameAndEmptyRoomsAreLeftOut() {
        #expect(home.rooms.map(\.name) == ["Living room", "Office", "Other"])
    }

    @Test func roomsKnowTheirGroupAndLights() {
        #expect(home.rooms[0].groupID == "g1")
        #expect(home.rooms[0].lightIDs == ["a"])
    }

    @Test func theWholeHomeHasItsOwnGroup() {
        #expect(home.allLightsGroupID == "g-all")
    }

    @Test func roomsKeepTheirType() {
        #expect(home.rooms[0].archetype == "living_room")
    }

    @Test func lightsOutsideAnyRoomGoToOther() {
        #expect(home.rooms.last?.groupID == nil)
        #expect(home.rooms.last?.lightIDs == ["c"])
    }

    @Test func aValidMirekMeansWhiteMode() {
        #expect(home.lights["a"]?.color == .temperature(mirek: 300))
        #expect(home.lights["a"]?.mirekRange == MirekRange(warmest: 500, coolest: 153))
    }

    @Test func anInvalidMirekMeansColorMode() {
        #expect(home.lights["b"]?.color == .xy(XY(x: 0.2, y: 0.1)))
    }

    @Test func aPlugHasNoDimmingOrColor() {
        let plug = home.lights["c"]
        #expect(plug?.brightness == nil)
        #expect(plug?.supportsColor == false)
        #expect(plug?.mirekRange == nil)
    }
}

struct HueEventTests {
    @Test func lightUpdatesChangeTheLight() throws {
        var home = Home(lights: ["a": .fixture(id: "a", isOn: false, brightness: 10)], rooms: [])
        let events: [HueEvent] = try decode("""
            [{"type": "update", "data": [
              {"id": "a", "type": "light", "on": {"on": true}, "dimming": {"brightness": 55.5}},
              {"id": "g", "type": "grouped_light", "on": {"on": true}}
            ]}]
            """)
        events.forEach { home.apply($0) }
        #expect(home.lights["a"]?.isOn == true)
        #expect(home.lights["a"]?.brightness == 55.5)
    }

    @Test func switchingToColorModeReplacesTheTemperature() throws {
        var home = Home(lights: ["a": .fixture(id: "a", color: .temperature(mirek: 300))], rooms: [])
        let events: [HueEvent] = try decode("""
            [{"type": "update", "data": [
              {"id": "a", "type": "light", "color": {"xy": {"x": 0.3, "y": 0.2}},
               "color_temperature": {"mirek": null, "mirek_valid": false}}
            ]}]
            """)
        events.forEach { home.apply($0) }
        #expect(home.lights["a"]?.color == .xy(XY(x: 0.3, y: 0.2)))
    }

    @Test func brightnessOnlyUpdatesKeepTheColor() throws {
        var home = Home(lights: ["a": .fixture(id: "a", color: .temperature(mirek: 300))], rooms: [])
        let events: [HueEvent] = try decode("""
            [{"type": "update", "data": [{"id": "a", "type": "light", "dimming": {"brightness": 20}}]}]
            """)
        events.forEach { home.apply($0) }
        #expect(home.lights["a"]?.color == .temperature(mirek: 300))
    }

    @Test func sceneStatusUpdatesChangeWhichSceneIsActive() throws {
        var home = Home(lights: [:], rooms: [.fixture(scenes: [
            RoomScene(id: "s1", name: "Relax", isActive: true, colors: []),
            RoomScene(id: "s2", name: "Bright", isActive: false, colors: []),
        ])])
        let events: [HueEvent] = try decode("""
            [{"type": "update", "data": [
              {"id": "s1", "type": "scene", "status": {"active": "inactive"}},
              {"id": "s2", "type": "scene", "status": {"active": "dynamic_palette"}}
            ]}]
            """)
        events.forEach { home.apply($0) }
        #expect(home.rooms[0].scenes.map(\.isActive) == [false, true])
    }

    @Test func activatingASceneDeactivatesTheRestOfTheRoom() {
        var home = Home(lights: [:], rooms: [.fixture(scenes: [
            RoomScene(id: "s1", name: "Relax", isActive: true, colors: []),
            RoomScene(id: "s2", name: "Bright", isActive: false, colors: []),
        ])])
        home.activate(scene: "s2")
        #expect(home.rooms[0].scenes.map(\.isActive) == [false, true])
    }

    @Test(arguments: [
        (#"{"type": "update", "data": [{"id": "a", "type": "light"}]}"#, false),
        (#"{"type": "update", "data": [{"id": "s", "type": "scene", "status": {"active": "static"}}]}"#, false),
        (#"{"type": "update", "data": [{"id": "s", "type": "scene", "metadata": {"name": "Cosy"}}]}"#, true),
        (#"{"type": "add", "data": [{"id": "s", "type": "scene"}]}"#, true),
        (#"{"type": "update", "data": [{"id": "r", "type": "room"}]}"#, true),
        (#"{"type": "update", "data": [{"id": "d", "type": "device"}]}"#, true),
        (#"{"type": "add", "data": [{"id": "a", "type": "light"}]}"#, true),
        (#"{"type": "delete", "data": [{"id": "s", "type": "motion"}]}"#, false),
    ])
    func structuralChangesRequireAReload(json: String, expected: Bool) throws {
        let event: HueEvent = try decode(json)
        #expect(event.requiresReload == expected)
    }
}

struct LightStateBodyTests {
    @Test func powerAndBrightnessAreEncodedForTheBridge() throws {
        #expect(try encoded(StatePatch(isOn: true, brightness: 40)) == #"{"dimming":{"brightness":40},"on":{"on":true}}"#)
    }

    @Test func colorsAreEncodedForTheBridge() throws {
        #expect(try encoded(StatePatch(color: .xy(XY(x: 0.5, y: 0.25)))) == #"{"color":{"xy":{"x":0.5,"y":0.25}}}"#)
        #expect(try encoded(StatePatch(color: .temperature(mirek: 300))) == #"{"color_temperature":{"mirek":300}}"#)
    }

    @Test func recallingASceneIsEncodedForTheBridge() throws {
        let body = String(decoding: try HueJSON.encoder.encode(SceneRecallBody()), as: UTF8.self)
        #expect(body == #"{"recall":{"action":"active"}}"#)
    }

    private func encoded(_ patch: StatePatch) throws -> String {
        String(decoding: try HueJSON.encoder.encode(LightStateBody(patch)), as: UTF8.self)
    }
}

struct PairingTests {
    @Test func theBridgeHandsOutAKeyOnceTheButtonIsPressed() throws {
        let key = try Pairing.appKey(from: Data(#"[{"success": {"username": "secret"}}]"#.utf8))
        #expect(key == "secret")
    }

    @Test func anUnpressedButtonMeansKeepWaiting() throws {
        let response = #"[{"error": {"type": 101, "address": "", "description": "link button not pressed"}}]"#
        #expect(try Pairing.appKey(from: Data(response.utf8)) == nil)
    }

    @Test func otherBridgeErrorsAreReported() {
        let response = #"[{"error": {"type": 7, "address": "", "description": "invalid value"}}]"#
        #expect(throws: HueError.bridge("invalid value")) { try Pairing.appKey(from: Data(response.utf8)) }
    }
}

struct BridgeDiscoveryTests {
    @Test func ipv6HostsAreBracketedForURLs() throws {
        let address = try #require(IPv6Address("fe80::1"))
        #expect(BridgeDiscovery.urlHost(.ipv6(address)) == "[fe80::1]")
    }

    @Test func ipv4HostsAreUsedAsIs() throws {
        let address = try #require(IPv4Address("192.168.1.2"))
        #expect(BridgeDiscovery.urlHost(.ipv4(address)) == "192.168.1.2")
    }
}

private func decode<Value: Decodable>(_ json: String) throws -> Value {
    try HueJSON.decoder.decode(Value.self, from: Data(json.utf8))
}

struct BridgeErrorTests {
    @Test func aRejectedCertificateMeansTheBridgeChanged() {
        #expect(bridgeError(URLError(.cancelled)) == .untrustedBridge)
    }

    @Test func otherErrorsPassThrough() {
        #expect(bridgeError(URLError(.timedOut)) == nil)
    }
}

private extension Room {
    static func fixture(scenes: [RoomScene]) -> Room {
        Room(id: "r", name: "Room", archetype: "other", groupID: "g", lightIDs: [], scenes: scenes)
    }
}
