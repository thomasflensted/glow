public struct MirekRange: Codable, Equatable, Sendable {
    public let warmest: Int
    public let coolest: Int

    public init(warmest: Int, coolest: Int) {
        self.warmest = warmest
        self.coolest = coolest
    }

    public func mirek(at position: Double) -> Int {
        let clamped = min(max(position, 0), 1)
        return Int((Double(warmest) - clamped * Double(warmest - coolest)).rounded())
    }

    public func position(of mirek: Int) -> Double {
        guard warmest != coolest else { return 0 }
        return min(max(Double(warmest - mirek) / Double(warmest - coolest), 0), 1)
    }
}
