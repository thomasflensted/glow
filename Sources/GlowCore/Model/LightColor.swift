public struct XY: Codable, Equatable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public enum LightColor: Codable, Equatable, Sendable {
    case xy(XY)
    case temperature(mirek: Int)
}
