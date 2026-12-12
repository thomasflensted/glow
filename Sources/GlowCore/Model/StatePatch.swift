public struct StatePatch: Equatable, Sendable {
    public var isOn: Bool?
    public var brightness: Double?
    public var color: LightColor?

    public init(isOn: Bool? = nil, brightness: Double? = nil, color: LightColor? = nil) {
        self.isOn = isOn
        self.brightness = brightness
        self.color = color
    }

    public func merging(_ newer: StatePatch) -> StatePatch {
        StatePatch(
            isOn: newer.isOn ?? isOn,
            brightness: newer.brightness ?? brightness,
            color: newer.color ?? color
        )
    }
}
