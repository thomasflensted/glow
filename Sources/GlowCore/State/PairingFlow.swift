import Observation

@MainActor
@Observable
public final class PairingFlow {
    public enum Step: Equatable {
        case searching
        case notFound
        case pressButton
        case failed(String)
    }

    public private(set) var step: Step = .searching

    public init() {}

    public func search() async -> Credentials? {
        step = .searching
        guard let host = await BridgeDiscovery.find(timeout: .seconds(5)) else {
            step = .notFound
            return nil
        }
        return await pair(host: host)
    }

    public func pair(host: String) async -> Credentials? {
        step = .pressButton
        let deadline = ContinuousClock.now + .seconds(90)
        while ContinuousClock.now < deadline, !Task.isCancelled {
            do {
                if let credentials = try await Pairing.attempt(host: host) { return credentials }
            } catch {
                step = .failed(error.localizedDescription)
                return nil
            }
            try? await Task.sleep(for: .seconds(1))
        }
        step = .failed("The button wasn't pressed in time.")
        return nil
    }
}
