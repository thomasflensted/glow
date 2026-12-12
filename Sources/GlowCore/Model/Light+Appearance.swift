extension Light {
    /// Roughly an incandescent bulb, shown for lights that report no color.
    static let warmWhiteMirek = 366

    public var displayColor: RGB {
        switch color {
        case .xy(let xy): ColorMath.rgb(xy)
        case .temperature(let mirek): ColorMath.rgb(mirek: mirek)
        case nil: ColorMath.rgb(mirek: Self.warmWhiteMirek)
        }
    }

    public var colorScale: ColorScale? {
        ColorScale(whites: mirekRange, hasHues: supportsColor)
    }

    /// nil when the light can't take any color. White-only lights turn a hue into a matching warmth.
    public func change(for choice: ColorChoice) -> LightChange? {
        switch choice {
        case .white(let mirek):
            if mirekRange != nil { return .temperature(mirek: mirek) }
            return supportsColor ? .color(ColorMath.xy(ColorMath.rgb(mirek: mirek))) : nil
        case .hue(let hue):
            if supportsColor { return .color(ColorMath.xy(hue: hue)) }
            return mirekRange.map { .temperature(mirek: $0.mirek(at: ColorMath.coolness(ofHue: hue))) }
        }
    }
}
