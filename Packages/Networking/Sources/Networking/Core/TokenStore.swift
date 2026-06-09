import Foundation

public protocol TokenStore: Sendable {
    func accessToken() async -> String?
    func refreshToken() async -> String?
    func saveTokens(access: String, refresh: String?, expiresAt: Date?) async
    func clear() async
}

public actor InMemoryTokenStore: TokenStore {
    private var access: String?
    private var refresh: String?
    private var expiresAt: Date?

    public init() {}
    public func accessToken() async -> String? { access }
    public func refreshToken() async -> String? { refresh }
    public func saveTokens(access: String, refresh: String?, expiresAt: Date?) async {
        self.access = access
        self.refresh = refresh
        self.expiresAt = expiresAt
    }
    public func clear() async {
        access = nil; refresh = nil; expiresAt = nil
    }
}
