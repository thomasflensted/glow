public struct HueEvent: Decodable, Sendable {
    let type: String
    let data: [ResourceUpdate]

    /// Rooms, devices and added or removed lights change the shape of the home, which updates don't describe.
    var requiresReload: Bool {
        data.contains { update in
            update.type == "room" || update.type == "device" || (type != "update" && update.type == "light")
        }
    }
}

struct ResourceUpdate: Decodable, Sendable {
    let id: String
    let type: String
    let on: OnState?
    let dimming: Dimming?
    let color: ColorState?
    let colorTemperature: ColorTemperatureState?

    var patch: StatePatch {
        StatePatch(isOn: on?.on, brightness: dimming?.brightness, color: activeColor(color, colorTemperature))
    }
}
