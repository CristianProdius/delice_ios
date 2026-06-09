import Foundation
import Observation
import Networking

@Observable
public final class SessionStore {
    public private(set) var user: User?
    public var isAuthenticated: Bool { user != nil }

    private let tokenStore: TokenStore
    private let userDefaults: UserDefaults
    private let userKey = "session.cachedUser"

    public init(tokenStore: TokenStore, userDefaults: UserDefaults = .standard) {
        self.tokenStore = tokenStore
        self.userDefaults = userDefaults
        self.user = Self.loadCachedUser(from: userDefaults, key: userKey)
    }

    public func setSession(_ session: AuthSession) async {
        await tokenStore.saveTokens(
            access: session.tokens.accessToken,
            refresh: session.tokens.refreshToken,
            expiresAt: session.tokens.expiresAt
        )
        cache(user: session.user)
        self.user = session.user
    }

    public func setUser(_ user: User) {
        cache(user: user)
        self.user = user
    }

    public func clear() async {
        await tokenStore.clear()
        userDefaults.removeObject(forKey: userKey)
        self.user = nil
    }

    private func cache(user: User) {
        if let data = try? JSONEncoder().encode(user) {
            userDefaults.set(data, forKey: userKey)
        }
    }

    private static func loadCachedUser(from defaults: UserDefaults, key: String) -> User? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(User.self, from: data)
    }
}
