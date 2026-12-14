/// A scene saved in the Hue app for a room.
public struct RoomScene: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    /// The bridge marks a scene active from its recall until a light in it changes.
    public var isActive: Bool
    /// One for each light the scene turns on.
    public var colors: [LightColor]

    /// nil when the scene turns every light off.
    public var displayColor: RGB? {
        ColorMath.average(colors.map(\.rgb))
    }
}
