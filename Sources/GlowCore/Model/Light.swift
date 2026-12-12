public struct Light: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    public var isOn: Bool
    /// nil when the light can't be dimmed.
    public var brightness: Double?
    public var color: LightColor?
    public let supportsColor: Bool
    /// nil when the light has no adjustable white.
    public let mirekRange: MirekRange?

    public init(
        id: String,
        name: String,
        isOn: Bool,
        brightness: Double?,
        color: LightColor?,
        supportsColor: Bool,
        mirekRange: MirekRange?
    ) {
        self.id = id
        self.name = name
        self.isOn = isOn
        self.brightness = brightness
        self.color = color
        self.supportsColor = supportsColor
        self.mirekRange = mirekRange
    }

    public mutating func apply(_ patch: StatePatch) {
        if let isOn = patch.isOn { self.isOn = isOn }
        if let brightness = patch.brightness, self.brightness != nil { self.brightness = brightness }
        if let color = patch.color, canShow(color) { self.color = color }
    }

    private func canShow(_ color: LightColor) -> Bool {
        switch color {
        case .xy: supportsColor
        case .temperature: mirekRange != nil
        }
    }
}
