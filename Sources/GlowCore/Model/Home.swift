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
}
