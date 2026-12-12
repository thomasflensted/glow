public struct RoomSummary: Equatable, Sendable {
    public let onCount: Int
    public let total: Int
    /// 0 when every light is off.
    public let brightness: Double
    /// nil when every light is off.
    public let color: RGB?
    /// The color the room's color bar shows: color bulbs lead, since white ones only follow along.
    public let referenceColor: LightColor?

    public init(lights: [Light]) {
        let lightsOn = lights.filter(\.isOn)
        onCount = lightsOn.count
        total = lights.count
        brightness = lightsOn.isEmpty
            ? 0
            : lightsOn.map { $0.brightness ?? 100 }.reduce(0, +) / Double(lightsOn.count)
        color = ColorMath.average(lightsOn.map(\.displayColor))
        let candidates = (lightsOn.isEmpty ? lights : lightsOn).sorted { $0.supportsColor && !$1.supportsColor }
        referenceColor = candidates.lazy.compactMap(\.color).first
    }

    public var isOn: Bool { onCount > 0 }

    public var status: String {
        switch onCount {
        case 0: "Off"
        case total: total == 1 ? "On" : "All on"
        default: "\(onCount) of \(total) on"
        }
    }
}
