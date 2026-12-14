import Foundation
import Testing
@testable import GlowCore

struct CredentialsMoveTests {
    let credentials = Credentials(host: "192.168.1.2", appKey: "key", publicKeyHash: Data([1]))

    @Test func credentialsInTheOldFileMoveToTheKeychain() {
        let file = MemoryStorage(credentials)
        let keychain = MemoryStorage()
        moveCredentials(from: file, to: keychain)
        #expect(keychain.value == credentials)
        #expect(file.value == nil)
    }

    @Test func theFileStaysWhenTheKeychainDoesntKeepThem() {
        let file = MemoryStorage(credentials)
        moveCredentials(from: file, to: MemoryStorage(keepsSaves: false))
        #expect(file.value == credentials)
    }

    @Test func nothingMovesWithoutAnOldFile() {
        let keychain = MemoryStorage(credentials)
        moveCredentials(from: MemoryStorage(), to: keychain)
        #expect(keychain.value == credentials)
    }
}

private final class MemoryStorage: ValueStorage {
    var value: Credentials?
    private let keepsSaves: Bool

    init(_ value: Credentials? = nil, keepsSaves: Bool = true) {
        self.value = value
        self.keepsSaves = keepsSaves
    }

    func load() -> Credentials? {
        value
    }

    func save(_ value: Credentials) {
        if keepsSaves { self.value = value }
    }

    func delete() {
        value = nil
    }
}
