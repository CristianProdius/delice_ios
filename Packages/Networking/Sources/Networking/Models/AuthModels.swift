import Foundation

public struct User: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let email: String
    public let name: String?
    public let firstName: String?
    public let lastName: String?
    public let image: String?
    public let role: String?
    public let locale: String?

    public init(id: String, email: String, name: String? = nil, firstName: String? = nil, lastName: String? = nil, image: String? = nil, role: String? = nil, locale: String? = nil) {
        self.id = id
        self.email = email
        self.name = name
        self.firstName = firstName
        self.lastName = lastName
        self.image = image
        self.role = role
        self.locale = locale
    }

    /// 1–2 uppercase initials derived from available name fields (or email as last resort).
    /// Apple Sign in returns `firstName`/`lastName` on first login; subsequent logins return them as nil,
    /// so we cache via the persisted session.
    public var initials: String? {
        let f = (firstName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let l = (lastName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !f.isEmpty || !l.isEmpty {
            let a = f.first.map { String($0) } ?? ""
            let b = l.first.map { String($0) } ?? ""
            let combined = (a + b).uppercased()
            return combined.isEmpty ? nil : combined
        }
        if let n = name?.trimmingCharacters(in: .whitespacesAndNewlines), !n.isEmpty {
            let parts = n.split(whereSeparator: { $0.isWhitespace })
            let a = parts.first?.first.map { String($0) } ?? ""
            let b = parts.count > 1 ? (parts.last?.first.map { String($0) } ?? "") : ""
            let combined = (a + b).uppercased()
            return combined.isEmpty ? nil : combined
        }
        if let prefix = email.split(separator: "@").first, let first = prefix.first {
            return String(first).uppercased()
        }
        return nil
    }

    /// Returns the `image` field as a `URL` if non-empty and parseable.
    public var imageURL: URL? {
        guard let s = image?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else { return nil }
        return URL(string: s)
    }
}

public struct AuthTokens: Codable, Equatable, Sendable {
    public let accessToken: String
    public let refreshToken: String?
    public let expiresAt: Date?

    public init(accessToken: String, refreshToken: String?, expiresAt: Date?) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
}

public struct AuthSession: Codable, Equatable, Sendable {
    public let user: User
    public let tokens: AuthTokens

    public init(user: User, tokens: AuthTokens) {
        self.user = user
        self.tokens = tokens
    }
}

public struct LoginRequest: Codable, Sendable {
    public let email: String
    public let password: String
    public init(email: String, password: String) { self.email = email; self.password = password }
}

public struct AppleLoginRequest: Codable, Sendable {
    public let identityToken: String   // base64url JWT from ASAuthorizationAppleIDCredential
    public let authorizationCode: String?
    public let nonce: String?
    public let firstName: String?
    public let lastName: String?
    public let email: String?

    public init(identityToken: String, authorizationCode: String?, nonce: String?, firstName: String?, lastName: String?, email: String?) {
        self.identityToken = identityToken
        self.authorizationCode = authorizationCode
        self.nonce = nonce
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
    }
}

public struct GoogleLoginRequest: Codable, Sendable {
    public let authCode: String
    public let codeVerifier: String
    public let redirectURI: String

    public init(authCode: String, codeVerifier: String, redirectURI: String) {
        self.authCode = authCode
        self.codeVerifier = codeVerifier
        self.redirectURI = redirectURI
    }
}

public struct RegisterRequest: Codable, Sendable {
    public let email: String
    public let password: String
    public let firstName: String?
    public let lastName: String?

    public init(email: String, password: String, firstName: String?, lastName: String?) {
        self.email = email
        self.password = password
        self.firstName = firstName
        self.lastName = lastName
    }
}
