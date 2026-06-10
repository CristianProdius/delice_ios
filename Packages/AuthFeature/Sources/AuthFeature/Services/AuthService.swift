import Foundation
import Networking

public protocol AuthServicing: Sendable {
    func login(email: String, password: String) async throws -> AuthSession
    func register(email: String, password: String, firstName: String?, lastName: String?) async throws -> AuthSession
    func appleSignIn(_ payload: AppleLoginRequest) async throws -> AuthSession
    func googleSignIn(_ payload: GoogleLoginRequest) async throws -> AuthSession
    func me() async throws -> User
    func logout() async throws
    func refresh(refreshToken: String) async throws -> AuthTokens
}

public struct AuthService: AuthServicing {
    private let api: APIClientProtocol

    public init(api: APIClientProtocol) { self.api = api }

    public func login(email: String, password: String) async throws -> AuthSession {
        let endpoint = try AuthEndpoints.login(LoginRequest(email: email, password: password))
        return try await api.send(endpoint)
    }

    public func register(email: String, password: String, firstName: String?, lastName: String?) async throws -> AuthSession {
        let endpoint = try AuthEndpoints.register(RegisterRequest(email: email, password: password, firstName: firstName, lastName: lastName))
        return try await api.send(endpoint)
    }

    public func appleSignIn(_ payload: AppleLoginRequest) async throws -> AuthSession {
        let endpoint = try AuthEndpoints.appleSignIn(payload)
        return try await api.send(endpoint)
    }

    public func googleSignIn(_ payload: GoogleLoginRequest) async throws -> AuthSession {
        let endpoint = try AuthEndpoints.googleSignIn(payload)
        return try await api.send(endpoint)
    }

    public func me() async throws -> User {
        try await api.send(AuthEndpoints.me())
    }

    public func logout() async throws {
        try await api.sendVoid(AuthEndpoints.logout())
    }

    public func refresh(refreshToken: String) async throws -> AuthTokens {
        let endpoint = try AuthEndpoints.refresh(refreshToken: refreshToken)
        return try await api.send(endpoint)
    }
}
