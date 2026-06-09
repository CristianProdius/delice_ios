import Foundation
import Security
import Networking

public actor KeychainTokenStore: TokenStore {
    private let service: String
    private let accessKey = "access_token"
    private let refreshKey = "refresh_token"

    public init(service: String = "com.delice.tokens") {
        self.service = service
    }

    public func accessToken() async -> String? { read(key: accessKey) }
    public func refreshToken() async -> String? { read(key: refreshKey) }

    public func saveTokens(access: String, refresh: String?, expiresAt: Date?) async {
        write(key: accessKey, value: access)
        if let refresh { write(key: refreshKey, value: refresh) }
    }

    public func clear() async {
        delete(key: accessKey); delete(key: refreshKey)
    }

    private func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:           kSecClassGenericPassword,
            kSecAttrService as String:     service,
            kSecAttrAccount as String:     key,
            kSecReturnData as String:      true,
            kSecMatchLimit as String:      kSecMatchLimitOne
        ]
        var item: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data,
              let str = String(data: data, encoding: .utf8) else { return nil }
        return str
    }

    private func write(key: String, value: String) {
        let data = Data(value.utf8)
        let base: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(base as CFDictionary)
        var attrs = base
        attrs[kSecValueData as String] = data
        attrs[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(attrs as CFDictionary, nil)
    }

    private func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
