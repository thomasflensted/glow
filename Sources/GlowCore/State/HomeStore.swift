import Observation

@MainActor
@Observable
public final class HomeStore {
    public enum Phase: Equatable {
        case needsPairing
        case connecting
        case ready
        case unreachable(String)
    }

    public private(set) var home: Home
    public private(set) var phase: Phase

    @ObservationIgnored private var client: BridgeClient?
    @ObservationIgnored private var connection: Task<Void, Never>?
    @ObservationIgnored private let throttle = Throttle()
    @ObservationIgnored private let credentialsStore = KeychainItem<Credentials>(account: "bridge")
    @ObservationIgnored private let homeCache = JSONFile<Home>(name: "home")

    public init() {
        home = homeCache.load() ?? .empty
        phase = .needsPairing
        moveCredentials(from: JSONFile<Credentials>(name: "bridge"), to: credentialsStore)
        if let credentials = credentialsStore.load() {
            connect(credentials)
        }
    }

    public func pair(_ credentials: Credentials) {
        credentialsStore.save(credentials)
        connect(credentials)
    }

    public func unpair() {
        connection?.cancel()
        client = nil
        credentialsStore.delete()
        homeCache.delete()
        home = .empty
        phase = .needsPairing
    }

    public func reconnect() {
        if let client {
            connect(client.credentials)
        }
    }

    public func set(_ change: LightChange, light id: String) {
        home.lights[id]?.apply(change.patch)
        submit([BridgeCommand(patch: change.patch, target: .light(id))])
    }

    public func set(_ change: LightChange, room: Room) {
        for id in room.lightIDs {
            home.lights[id]?.apply(change.patch)
        }
        submit(BridgeCommand.sending(change.patch, toGroup: room.groupID, orLights: room.lightIDs))
    }

    public func setAllLights(on isOn: Bool) {
        let patch = LightChange.power(isOn).patch
        let ids = Array(home.lights.keys)
        for id in ids {
            home.lights[id]?.apply(patch)
        }
        submit(BridgeCommand.sending(patch, toGroup: home.allLightsGroupID, orLights: ids))
    }

    public func setColor(_ choice: ColorChoice, room: Room) {
        let plan = RoomColorPlan(choice: choice, lights: home.lights(in: room))
        for id in room.lightIDs {
            if let patch = plan.patch(for: id) {
                home.lights[id]?.apply(patch)
            }
        }
        submit(plan.commands(group: room.groupID))
    }

    public func recall(_ scene: RoomScene) {
        home.activate(scene: scene.id)
        guard let client else { return }
        Task {
            do {
                try await client.recall(scene: scene.id)
            } catch {
                try? await reload(client)
            }
        }
    }

    private func connect(_ credentials: Credentials) {
        connection?.cancel()
        do {
            let client = try BridgeClient(credentials: credentials)
            self.client = client
            phase = home.rooms.isEmpty ? .connecting : .ready
            connection = Task { await stayConnected(client) }
        } catch {
            phase = .unreachable(error.localizedDescription)
        }
    }

    private func stayConnected(_ initialClient: BridgeClient) async {
        var client = initialClient
        while !Task.isCancelled {
            do {
                try await reload(client)
                if client.credentials != initialClient.credentials {
                    credentialsStore.save(client.credentials)
                    self.client = client
                }
            } catch {
                guard !Task.isCancelled else { return }
                phase = .unreachable(error.localizedDescription)
                if let moved = await relocated(client) {
                    client = moved
                } else {
                    try? await Task.sleep(for: .seconds(3))
                }
                continue
            }
            try? await client.streamEvents { [weak self] events in self?.receive(events) }
            try? await Task.sleep(for: .seconds(1))
        }
    }

    private func reload(_ client: BridgeClient) async throws {
        let fresh = try await client.fetchHome()
        home = fresh
        phase = .ready
        homeCache.save(fresh)
    }

    /// The bridge's address can change, for example when DHCP hands out a new one or the Mac switches network.
    private func relocated(_ client: BridgeClient) async -> BridgeClient? {
        guard let host = await BridgeDiscovery.find(timeout: .seconds(3)), host != client.credentials.host else {
            return nil
        }
        var credentials = client.credentials
        credentials.host = host
        return try? BridgeClient(credentials: credentials)
    }

    private func receive(_ events: [HueEvent]) {
        if events.contains(where: \.requiresReload), let client {
            Task { try? await reload(client) }
            return
        }
        events.forEach { home.apply($0) }
    }

    private func submit(_ commands: [BridgeCommand]) {
        for command in commands {
            throttle.submit(command.patch, to: command.target) { [weak self] merged in
                guard let client = self?.client else { return }
                do {
                    try await client.send(merged, to: command.target)
                } catch {
                    try? await self?.reload(client)
                }
            }
        }
    }
}
