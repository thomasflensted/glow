struct ResourceList<Item: Decodable>: Decodable {
    let errors: [BridgeMessage]
    let data: [Item]
}

struct BridgeMessage: Decodable {
    let description: String
}

struct ResourceRef: Decodable {
    let rid: String
    let rtype: String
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

struct RoomResource: Decodable {
    let id: String
    let metadata: Metadata
    let children: [ResourceRef]
    let services: [ResourceRef]
}
