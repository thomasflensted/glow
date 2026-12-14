/// A room's color goes to its group as one command following the color bulbs;
/// lights that need something else, such as white-only bulbs, get their own.
public struct RoomColorPlan: Equatable, Sendable {
    public let shared: StatePatch?
    public let individual: [String: StatePatch]
    private let sharedLightIDs: [String]

    public init(choice: ColorChoice, lights: [Light]) {
        let patches = lights
            .colorBulbsFirst()
            .compactMap { light in light.change(for: choice).map { (lightID: light.id, patch: $0.patch) } }
        let shared = patches.first?.patch
        self.shared = shared
        sharedLightIDs = patches.filter { $0.patch == shared }.map(\.lightID)
        individual = Dictionary(
            patches.filter { $0.patch != shared },
            uniquingKeysWith: { first, _ in first }
        )
    }

    public func patch(for lightID: String) -> StatePatch? {
        individual[lightID] ?? shared
    }

    func commands(group groupID: String?) -> [BridgeCommand] {
        let sharedCommands = shared.map { BridgeCommand.sending($0, toGroup: groupID, orLights: sharedLightIDs) } ?? []
        let individualCommands = individual
            .sorted { $0.key < $1.key }
            .map { BridgeCommand(patch: $0.value, target: .light($0.key)) }
        return sharedCommands + individualCommands
    }
}
