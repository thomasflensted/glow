public enum ColorChoice: Equatable, Sendable {
    case white(mirek: Int)
    case hue(Double)
}

/// One bar for every color a light can take: whites from warm to cool, then the hues,
/// starting at azure so the coolest white blends into them.
public struct ColorScale: Equatable, Sendable {
    public struct Stop: Equatable, Sendable {
        public let location: Double
        public let color: RGB
    }

    static let firstHue = 0.58
    private static let blendWidth = 0.03

    let whites: MirekRange?
    let hasHues: Bool

    public init?(whites: MirekRange?, hasHues: Bool) {
        guard whites != nil || hasHues else { return nil }
        self.whites = whites
        self.hasHues = hasHues
    }

    public init?(lights: [Light]) {
        let ranges = lights.compactMap(\.mirekRange)
        let whites = ranges.map(\.warmest).max().flatMap { warmest in
            ranges.map(\.coolest).min().map { MirekRange(warmest: warmest, coolest: $0) }
        }
        self.init(whites: whites, hasHues: lights.contains(where: \.supportsColor))
    }

    private var whitesEnd: Double {
        whites == nil ? 0 : hasHues ? 0.3 : 1
    }

    public func choice(at position: Double) -> ColorChoice {
        let position = min(max(position, 0), 1)
        if let whites, position < whitesEnd || !hasHues {
            return .white(mirek: whites.mirek(at: position / whitesEnd))
        }
        return .hue(Self.hue(at: (position - whitesEnd) / (1 - whitesEnd)))
    }

    public func position(of color: LightColor) -> Double? {
        switch color {
        case .temperature(let mirek):
            whites.map { $0.position(of: mirek) * whitesEnd }
        case .xy(let xy):
            hasHues ? whitesEnd + Self.offset(ofHue: ColorMath.hue(of: ColorMath.rgb(xy))) * (1 - whitesEnd) : nil
        }
    }

    public var stops: [Stop] {
        let whiteStops: [Stop] = whites.map { whites in
            [0, 0.5, 1].map {
                let location = $0 * whitesEnd - (hasHues && $0 == 1 ? Self.blendWidth : 0)
                return Stop(location: location, color: ColorMath.rgb(mirek: whites.mirek(at: $0)))
            }
        } ?? []
        let hueStops: [Stop] = hasHues
            ? stride(from: 0, through: 1, by: 1.0 / 12).map {
                let location = whitesEnd + $0 * (1 - whitesEnd) + (whites != nil && $0 == 0 ? Self.blendWidth : 0)
                return Stop(location: location, color: ColorMath.rgb(hue: Self.hue(at: $0)))
            }
            : []
        return whiteStops + hueStops
    }

    private static func hue(at offset: Double) -> Double {
        (firstHue + offset).truncatingRemainder(dividingBy: 1)
    }

    private static func offset(ofHue hue: Double) -> Double {
        (hue - firstHue + 1).truncatingRemainder(dividingBy: 1)
    }
}
