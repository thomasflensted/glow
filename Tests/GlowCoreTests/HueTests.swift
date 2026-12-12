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
        home = Home(lights: lights, devices: devices, rooms: rooms, bridgeHomes: bridgeHomes)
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

    @Test(arguments: [
        (#"{"type": "update", "data": [{"id": "a", "type": "light"}]}"#, false),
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
