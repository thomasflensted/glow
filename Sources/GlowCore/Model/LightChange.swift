public enum LightChange: Equatable, Sendable {
    case power(Bool)
    case brightness(Double)
    case color(XY)
    case temperature(mirek: Int)

    public var patch: StatePatch {
        switch self {
        case .power(let isOn): StatePatch(isOn: isOn)
        case .brightness(let brightness) where brightness <= 0: StatePatch(isOn: false)
        case .brightness(let brightness): StatePatch(isOn: true, brightness: brightness)
        case .color(let xy): StatePatch(isOn: true, color: .xy(xy))
        case .temperature(let mirek): StatePatch(isOn: true, color: .temperature(mirek: mirek))
        }
    }
}
