struct BridgeCommand: Equatable, Sendable {
    let patch: StatePatch
    let target: ControlTarget

    static func sending(_ patch: StatePatch, toGroup groupID: String?, orLights lightIDs: [String]) -> [BridgeCommand] {
        if let groupID {
            return [BridgeCommand(patch: patch, target: .group(groupID))]
        }
        return lightIDs.map { BridgeCommand(patch: patch, target: .light($0)) }
    }
}
