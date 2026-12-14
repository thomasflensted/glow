public struct MirekRange: Codable, Equatable, Sendable {
    public let warmest: Int
    public let coolest: Int

    public init(warmest: Int, coolest: Int) {
        self.warmest = warmest
        self.coolest = coolest
    }

    public func mirek(at position: Double) -> Int {
        Int((Double(warmest) - position.clamped(to: 0...1) * Double(warmest - coolest)).rounded())
    }

    public func position(of mirek: Int) -> Double {
        guard warmest != coolest else { return 0 }
        return (Double(warmest - mirek) / Double(warmest - coolest)).clamped(to: 0...1)
    }
}
