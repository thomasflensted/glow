import Foundation

/// BridgeTrust cancels the TLS challenge when the bridge's key doesn't match the pinned one.
func bridgeError(_ error: any Error) -> HueError? {
    switch error {
    case URLError.cancelled: .untrustedBridge
    default: nil
    }
}
