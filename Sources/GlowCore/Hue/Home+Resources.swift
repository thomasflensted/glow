import Foundation

extension Home {
    init(lights: [LightResource], devices: [DeviceResource], rooms: [RoomResource], bridgeHomes: [BridgeHomeResource], scenes: [SceneResource]) {
        let devicesByID = Dictionary(devices.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let mappedLights = Dictionary(
            lights.map { ($0.id, Light($0, name: devicesByID[$0.owner.rid]?.metadata.name ?? "Light")) },
            uniquingKeysWith: { first, _ in first }
        )
        let scenesByRoom = Dictionary(grouping: scenes, by: \.group.rid)

        var mappedRooms = rooms
            .map { room in
                Room(
                    id: room.id,
                    name: room.metadata.name,
                    archetype: room.metadata.archetype ?? "other",
                    groupID: room.services.first { $0.rtype == "grouped_light" }?.rid,
                    lightIDs: room.children
                        .flatMap { lightIDs(of: $0, devicesByID: devicesByID) }
                        .filter { mappedLights[$0] != nil },
                    scenes: (scenesByRoom[room.id] ?? [])
                        .map { RoomScene($0) }
                        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
                )
            }
            .filter { !$0.lightIDs.isEmpty }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

        let roomed = Set(mappedRooms.flatMap(\.lightIDs))
        let unroomed = mappedLights.keys.filter { !roomed.contains($0) }.sorted()
        if !unroomed.isEmpty {
            mappedRooms.append(Room(id: "unroomed", name: "Other", archetype: "other", groupID: nil, lightIDs: unroomed, scenes: []))
        }

        self.init(
            lights: mappedLights,
            rooms: mappedRooms,
            allLightsGroupID: bridgeHomes.first?.services.first { $0.rtype == "grouped_light" }?.rid
        )
    }
}

private func lightIDs(of child: ResourceRef, devicesByID: [String: DeviceResource]) -> [String] {
    switch child.rtype {
    case "light": [child.rid]
    case "device": devicesByID[child.rid]?.services.filter { $0.rtype == "light" }.map(\.rid) ?? []
    default: []
    }
}

private extension RoomScene {
    init(_ resource: SceneResource) {
        self.init(
            id: resource.id,
            name: resource.metadata.name,
            isActive: resource.status?.isActive ?? false,
            colors: resource.actions.compactMap(\.action.lightColor)
        )
    }
}

private extension Light {
    init(_ resource: LightResource, name: String) {
        self.init(
            id: resource.id,
            name: name,
            isOn: resource.on.on,
            brightness: resource.dimming?.brightness,
            color: activeColor(resource.color, resource.colorTemperature),
            supportsColor: resource.color != nil,
            mirekRange: resource.colorTemperature?.mirekSchema.map {
                MirekRange(warmest: $0.mirekMaximum, coolest: $0.mirekMinimum)
            }
        )
    }
}
