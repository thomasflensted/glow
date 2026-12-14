extension Light {
    /// Roughly an incandescent bulb, shown for lights that report no color.
    static let warmWhiteMirek = 366

    public var displayColor: RGB {
        (color ?? .temperature(mirek: Self.warmWhiteMirek)).rgb
    }

    public var colorScale: ColorScale? {
        ColorScale(whites: mirekRange, hasHues: supportsColor)
    }
}
