/// A room's color goes to its group as one command following the color bulbs;
/// lights that need something else, such as white-only bulbs, get their own.
public struct RoomColorPlan: Equatable, Sendable {
    public let shared: StatePatch?
    public let individual: [String: StatePatch]

    public init(choice: ColorChoice, lights: [Light]) {
        let patches = lights
            .sorted { $0.supportsColor && !$1.supportsColor }
            .compactMap { light in light.change(for: choice).map { (light.id, $0.patch) } }
        let shared = patches.first?.1
        self.shared = shared
        individual = Dictionary(
            patches.filter { $0.1 != shared },
            uniquingKeysWith: { first, _ in first }
        )
    }

    public func patch(for lightID: String) -> StatePatch? {
        individual[lightID] ?? shared
    }
}
