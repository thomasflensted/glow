import CryptoKit
import Foundation
import Security
import Synchronization

/// The bridge's certificate is signed by Signify's private CA, so its public key is pinned on first use, at pairing.
final class BridgeTrust: NSObject, URLSessionDelegate, Sendable {
    private let pinnedKeyHash: Data?
    private let seenKeyHash = Mutex<Data?>(nil)

    init(pinnedKeyHash: Data?) {
        self.pinnedKeyHash = pinnedKeyHash
    }

    var observedKeyHash: Data? {
        seenKeyHash.withLock { $0 }
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let trust = challenge.protectionSpace.serverTrust,
              let hash = Self.publicKeyHash(of: trust)
        else { return (.performDefaultHandling, nil) }
        guard pinnedKeyHash == nil || pinnedKeyHash == hash else { return (.cancelAuthenticationChallenge, nil) }
        seenKeyHash.withLock { $0 = hash }
        return (.useCredential, URLCredential(trust: trust))
    }

    private static func publicKeyHash(of trust: SecTrust) -> Data? {
        guard let key = SecTrustCopyKey(trust),
              let external = SecKeyCopyExternalRepresentation(key, nil),
              let bytes = CFDataGetBytePtr(external)
        else { return nil }
        return Data(SHA256.hash(data: Data(bytes: bytes, count: CFDataGetLength(external))))
    }
}
