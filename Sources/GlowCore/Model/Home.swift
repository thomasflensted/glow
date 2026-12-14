import Foundation

public struct Home: Codable, Equatable, Sendable {
    public var lights: [String: Light]
    public var rooms: [Room]
    /// The bridge's group of every light, for switching the whole home with one command.
    public var allLightsGroupID: String?

    public static let empty = Home(lights: [:], rooms: [])

    public var anyLightOn: Bool {
        lights.values.contains(where: \.isOn)
    }

    public func lights(in room: Room) -> [Light] {
        room.lightIDs
            .compactMap { lights[$0] }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// A room shows one scene at a time.
    public mutating func activate(scene id: String) {
        for room in rooms.indices where rooms[room].scenes.contains(where: { $0.id == id }) {
            for scene in rooms[room].scenes.indices {
                rooms[room].scenes[scene].isActive = rooms[room].scenes[scene].id == id
            }
        }
    }

    mutating func setScene(_ id: String, isActive: Bool) {
        for room in rooms.indices {
            for scene in rooms[room].scenes.indices where rooms[room].scenes[scene].id == id {
                rooms[room].scenes[scene].isActive = isActive
            }
        }
    }
}
