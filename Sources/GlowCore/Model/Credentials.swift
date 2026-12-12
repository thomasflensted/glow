import Foundation

public struct Credentials: Codable, Equatable, Sendable {
    /// Ready to use in a URL: IPv6 addresses are bracketed.
    public var host: String
    public let appKey: String
    public let publicKeyHash: Data
}
