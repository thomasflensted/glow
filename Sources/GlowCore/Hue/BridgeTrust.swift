import CryptoKit
import Foundation
import Security
import Synchronization

/// The bridge's certificate is signed by Signify's private CA, so its public key is pinned on first use, at pairing.
final class BridgeTrust: NSObject, URLSessionDelegate, Sendable {
    private let pinnedKeyHash: Data?
    private let seenKeyHash = Mutex<Data?>(nil)
    private let rejectedKey = Mutex(false)

    init(pinnedKeyHash: Data?) {
        self.pinnedKeyHash = pinnedKeyHash
    }

    var observedKeyHash: Data? {
        seenKeyHash.withLock { $0 }
    }

    /// URLSession reports a refused challenge only as a cancelled request, so the trust says why.
    var rejection: HueError? {
        rejectedKey.withLock { $0 } ? .untrustedBridge : nil
    }

    func admits(keyHash hash: Data) -> Bool {
        guard pinnedKeyHash == nil || pinnedKeyHash == hash else {
            rejectedKey.withLock { $0 = true }
            return false
        }
        seenKeyHash.withLock { $0 = hash }
        return true
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let trust = challenge.protectionSpace.serverTrust,
              let hash = Self.publicKeyHash(of: trust)
        else { return (.performDefaultHandling, nil) }
        guard admits(keyHash: hash) else { return (.cancelAuthenticationChallenge, nil) }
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
