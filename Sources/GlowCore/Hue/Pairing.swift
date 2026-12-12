import Foundation

public enum Pairing {
    /// nil while the bridge's link button hasn't been pressed.
    public static func attempt(host: String) async throws -> Credentials? {
        let trust = BridgeTrust(pinnedKeyHash: nil)
        let session = URLSession(configuration: .ephemeral, delegate: trust, delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }

        var request = URLRequest(url: try bridgeURL(host: host).appending(path: "api"), timeoutInterval: 5)
        request.httpMethod = "POST"
        request.httpBody = Data(#"{"devicetype":"glow#mac"}"#.utf8)
        let (data, _) = try await session.data(for: request)

        guard let appKey = try appKey(from: data), let keyHash = trust.observedKeyHash else { return nil }
        return Credentials(host: host, appKey: appKey, publicKeyHash: keyHash)
    }

    static func appKey(from response: Data) throws -> String? {
        let results = try HueJSON.decoder.decode([PairResult].self, from: response)
        if let error = results.first?.error, error.type != linkButtonNotPressed {
            throw HueError.bridge(error.description)
        }
        return results.first?.success?.username
    }

    private static let linkButtonNotPressed = 101

    private struct PairResult: Decodable {
        let success: Success?
        let error: Failure?

        struct Success: Decodable {
            let username: String
        }

        struct Failure: Decodable {
            let type: Int
            let description: String
        }
    }
}
