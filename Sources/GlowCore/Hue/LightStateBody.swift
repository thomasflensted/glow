struct LightStateBody: Encodable {
    let on: OnState?
    let dimming: Dimming?
    let color: ColorState?
    let colorTemperature: Mirek?

    struct Mirek: Encodable {
        let mirek: Int
    }

    init(_ patch: StatePatch) {
        on = patch.isOn.map(OnState.init)
        dimming = patch.brightness.map(Dimming.init)
        switch patch.color {
        case .xy(let xy):
            color = ColorState(xy: xy)
            colorTemperature = nil
        case .temperature(let mirek):
            color = nil
            colorTemperature = Mirek(mirek: mirek)
        case nil:
            color = nil
            colorTemperature = nil
        }
    }
}
