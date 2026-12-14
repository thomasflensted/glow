import Foundation

public struct BridgeClient: Sendable {
    public let credentials: Credentials
    private let baseURL: URL
    private let trust: BridgeTrust
    private let session: URLSession

    public init(credentials: Credentials) throws {
        self.credentials = credentials
        baseURL = try bridgeURL(host: credentials.host)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 5
        trust = BridgeTrust(pinnedKeyHash: credentials.publicKeyHash)
        session = URLSession(configuration: configuration, delegate: trust, delegateQueue: nil)
    }

    public func fetchHome() async throws -> Home {
        async let lights: [LightResource] = load(request("clip/v2/resource/light"))
        async let devices: [DeviceResource] = load(request("clip/v2/resource/device"))
        async let rooms: [RoomResource] = load(request("clip/v2/resource/room"))
        async let bridgeHomes: [BridgeHomeResource] = load(request("clip/v2/resource/bridge_home"))
        async let scenes: [SceneResource] = load(request("clip/v2/resource/scene"))
        return try await Home(lights: lights, devices: devices, rooms: rooms, bridgeHomes: bridgeHomes, scenes: scenes)
    }

    public func send(_ patch: StatePatch, to target: ControlTarget) async throws {
        var request = request(target.path)
        request.httpMethod = "PUT"
        request.httpBody = try HueJSON.encoder.encode(LightStateBody(patch))
        let _: [ResourceRef] = try await load(request)
    }

    public func recall(scene id: String) async throws {
        var request = request("clip/v2/resource/scene/\(id)")
        request.httpMethod = "PUT"
        request.httpBody = try HueJSON.encoder.encode(SceneRecallBody())
        let _: [ResourceRef] = try await load(request)
    }

    /// Returns when the bridge closes the stream.
    public func streamEvents(_ receive: @MainActor @Sendable ([HueEvent]) -> Void) async throws {
        var request = request("eventstream/clip/v2")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 600
        let (bytes, _) = try await session.bytes(for: request)
        for try await line in bytes.lines where line.hasPrefix("data:") {
            await receive(try HueJSON.decoder.decode([HueEvent].self, from: Data(line.dropFirst(5).utf8)))
        }
    }

    private func request(_ path: String) -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.setValue(credentials.appKey, forHTTPHeaderField: "hue-application-key")
        return request
    }

    private func load<Item: Decodable>(_ request: URLRequest) async throws -> [Item] {
        let data: Data
        do {
            (data, _) = try await session.data(for: request)
        } catch {
            throw trust.rejection ?? error
        }
        let list = try HueJSON.decoder.decode(ResourceList<Item>.self, from: data)
        if let error = list.errors.first { throw HueError.bridge(error.description) }
        return list.data
    }
}
