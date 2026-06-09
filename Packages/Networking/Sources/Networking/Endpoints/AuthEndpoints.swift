import Foundation

public enum AuthEndpoints {
    public static func login(_ body: LoginRequest) throws -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/login", method: .post,
                    body: try JSONEncoder().encode(body), requiresAuth: false)
    }

    public static func register(_ body: RegisterRequest) throws -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/register", method: .post,
                    body: try JSONEncoder().encode(body), requiresAuth: false)
    }

    public static func appleSignIn(_ body: AppleLoginRequest) throws -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/apple", method: .post,
                    body: try JSONEncoder().encode(body), requiresAuth: false)
    }

    public static func googleSignIn(_ body: GoogleLoginRequest) throws -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/google", method: .post,
                    body: try JSONEncoder().encode(body), requiresAuth: false)
    }

    public static func refresh(refreshToken: String) throws -> APIEndpoint {
        struct R: Encodable { let refreshToken: String }
        return APIEndpoint(path: "/api/mobile/auth/refresh", method: .post,
                           body: try JSONEncoder().encode(R(refreshToken: refreshToken)),
                           requiresAuth: false)
    }

    public static func me() -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/me", method: .get)
    }

    public static func logout() -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/auth/logout", method: .post)
    }
}
