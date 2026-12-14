struct ResourceList<Item: Decodable>: Decodable {
    let errors: [BridgeMessage]
    let data: [Item]
}

struct BridgeMessage: Decodable {
    let description: String
}

struct ResourceRef: Decodable {
    let rid: String
    let rtype: ResourceType
}

enum ResourceType: String, Decodable {
    case light, device, room, scene
    case groupedLight = "grouped_light"
    /// The bridge has many more types, which Glow has no use for.
    case other

    init(from decoder: any Decoder) throws {
        self = ResourceType(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .other
    }
}

struct Metadata: Decodable {
    let name: String
    let archetype: String?
}

struct OnState: Codable {
    let on: Bool
}

struct Dimming: Codable {
    let brightness: Double
}

struct ColorState: Codable {
    let xy: XY?
}

struct ColorTemperatureState: Decodable {
    let mirek: Int?
    let mirekValid: Bool?
    let mirekSchema: MirekSchema?
}

struct MirekSchema: Decodable {
    let mirekMinimum: Int
    let mirekMaximum: Int
}

struct LightResource: Decodable {
    let id: String
    let owner: ResourceRef
    let on: OnState
    let dimming: Dimming?
    let color: ColorState?
    let colorTemperature: ColorTemperatureState?
}

struct BridgeHomeResource: Decodable {
    let services: [ResourceRef]
}

struct DeviceResource: Decodable {
    let id: String
    let metadata: Metadata
    let services: [ResourceRef]
}

struct SceneResource: Decodable {
    let id: String
    let metadata: Metadata
    let group: ResourceRef
    let status: SceneStatus?
    let actions: [SceneAction]
}

struct SceneAction: Decodable {
    let action: SceneLightState
}

struct SceneLightState: Decodable {
    let on: OnState?
    let color: ColorState?
    let colorTemperature: ColorTemperatureState?

    /// nil when the scene turns the light off. Scenes leave out mirek_valid, and lights given neither color glow warm white.
    var lightColor: LightColor? {
        guard on?.on != false else { return nil }
        return colorTemperature?.mirek.map(LightColor.temperature)
            ?? color?.xy.map(LightColor.xy)
            ?? .temperature(mirek: Light.warmWhiteMirek)
    }
}

struct SceneStatus: Decodable {
    /// "inactive", "static" or "dynamic_palette".
    let active: String

    var isActive: Bool {
        active != "inactive"
    }
}

struct RoomResource: Decodable {
    let id: String
    let metadata: Metadata
    let children: [ResourceRef]
    let services: [ResourceRef]
}
