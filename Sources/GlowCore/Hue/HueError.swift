import Foundation

public enum HueError: LocalizedError, Equatable {
    case bridge(String)
    case invalidHost(String)
    case untrustedBridge

    public var errorDescription: String? {
        switch self {
        case .bridge(let message): "The bridge said: \(message)"
        case .invalidHost(let host): "\(host) isn't a valid address."
        case .untrustedBridge: "The bridge's identity changed since you paired it. Pair again to trust it."
        }
    }
}
