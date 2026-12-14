import Foundation
import Testing
@testable import GlowCore

struct BridgeTrustTests {
    let pinned = Data([1])
    let other = Data([2])

    @Test func anUnpairedBridgeIsTrustedAndItsKeyRemembered() {
        let trust = BridgeTrust(pinnedKeyHash: nil)
        #expect(trust.admits(keyHash: other))
        #expect(trust.observedKeyHash == other)
    }

    @Test func aPairedBridgeMustShowThePinnedKey() {
        let trust = BridgeTrust(pinnedKeyHash: pinned)
        #expect(trust.admits(keyHash: pinned))
        #expect(!trust.admits(keyHash: other))
    }

    @Test func aRejectedKeyMeansTheBridgeChanged() {
        let trust = BridgeTrust(pinnedKeyHash: pinned)
        _ = trust.admits(keyHash: other)
        #expect(trust.rejection == .untrustedBridge)
    }

    @Test func aTrustThatRejectedNothingHasNothingToReport() {
        let trust = BridgeTrust(pinnedKeyHash: pinned)
        _ = trust.admits(keyHash: pinned)
        #expect(trust.rejection == nil)
    }
}
