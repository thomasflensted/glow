import Foundation
import Network
import Synchronization

public enum BridgeDiscovery {
    /// The URL-ready host of the first bridge found over Bonjour, or nil if none answers in time.
    public static func find(timeout: Duration) async -> String? {
        await withCheckedContinuation { continuation in
            Search(continuation).start(timeout: timeout)
        }
    }

    static func urlHost(_ host: NWEndpoint.Host) -> String {
        switch host {
        case .ipv6(let address): "[\(address)]"
        default: "\(host)"
        }
    }
}

private final class Search: Sendable {
    private let continuation: Mutex<CheckedContinuation<String?, Never>?>
    private let browser = NWBrowser(for: .bonjour(type: "_hue._tcp", domain: nil), using: .tcp)
    private let queue = DispatchQueue(label: "Glow.BridgeDiscovery")

    init(_ continuation: CheckedContinuation<String?, Never>) {
        self.continuation = Mutex(continuation)
    }

    func start(timeout: Duration) {
        browser.browseResultsChangedHandler = { [self] results, _ in
            if let result = results.first {
                resolve(result.endpoint)
            }
        }
        browser.start(queue: queue)
        queue.asyncAfter(deadline: .now() + .milliseconds(Int(timeout / .milliseconds(1)))) { [self] in
            finish(nil)
        }
    }

    private func resolve(_ service: NWEndpoint) {
        let connection = NWConnection(to: service, using: .tcp)
        connection.stateUpdateHandler = { [self] state in
            guard case .ready = state else { return }
            if case .hostPort(let host, _)? = connection.currentPath?.remoteEndpoint {
                finish(BridgeDiscovery.urlHost(host))
            }
            connection.cancel()
        }
        connection.start(queue: queue)
    }

    private func finish(_ host: String?) {
        continuation.withLock {
            $0?.resume(returning: host)
            $0 = nil
        }
        browser.cancel()
    }
}
