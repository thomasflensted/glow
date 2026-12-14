public struct HueEvent: Decodable, Sendable {
    let type: String
    let data: [ResourceUpdate]

    /// Rooms, devices, added or removed lights, and added, removed or renamed scenes change the shape of the home, which updates don't describe.
    var requiresReload: Bool {
        data.contains { update in
            update.type == .room || update.type == .device
                || (type != "update" && update.type == .light)
                || (update.type == .scene && (type != "update" || update.status == nil))
        }
    }
}

struct ResourceUpdate: Decodable, Sendable {
    let id: String
    let type: ResourceType
    let on: OnState?
    let dimming: Dimming?
    let color: ColorState?
    let colorTemperature: ColorTemperatureState?
    let status: SceneStatus?

    var patch: StatePatch {
        StatePatch(isOn: on?.on, brightness: dimming?.brightness, color: activeColor(color, colorTemperature))
    }
}
