import Foundation
import Security

/// The Security API only takes untyped CF dictionaries, so this file bridges with `as`.
/// On macOS the item goes in the login keychain: the data protection keychain needs entitlements ad-hoc signed builds can't have.
struct KeychainItem<Value: Codable>: ValueStorage, Sendable {
    private let account: String

    init(account: String) {
        self.account = account
    }

    func load() -> Value? {
        var result: CFTypeRef?
        let query = identity.merging([kSecReturnData as String: true]) { $1 }
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return try? JSONDecoder().decode(Value.self, from: data)
    }

    func save(_ value: Value) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        let contents: [String: Any] = [kSecValueData as String: data]
        if SecItemUpdate(identity as CFDictionary, contents as CFDictionary) == errSecItemNotFound {
            SecItemAdd(identity.merging(contents) { $1 } as CFDictionary, nil)
        }
    }

    func delete() {
        SecItemDelete(identity as CFDictionary)
    }

    private var identity: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "Glow",
            kSecAttrAccount as String: account,
        ]
    }
}
