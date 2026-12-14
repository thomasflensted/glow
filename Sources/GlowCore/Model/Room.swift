public struct Room: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    /// The room type picked in the Hue app, such as "bedroom".
    public var archetype: String
    /// The bridge's group for the whole room; nil for lights that belong to no room.
    public var groupID: String?
    public var lightIDs: [String]
    public var scenes: [RoomScene]

    /// A room with one light already shows everything that light offers.
    public var opensToShowLights: Bool {
        lightIDs.count > 1
    }
}
