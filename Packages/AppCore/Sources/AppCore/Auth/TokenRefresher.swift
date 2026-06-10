import Foundation
import Networking

/// Performs the refresh-token HTTP call directly (not via `APIClient`) to break
/// the circular dependency between `APIClient` and `AuthService`.
///
/// `APIClient` holds this as its `AuthRefreshing` seam; when a request hits 401,
/// this refreshes tokens and persists them to the shared `TokenStore` before
/// `APIClient` retries the original request once with the new Bearer.
public final class TokenRefresher: AuthRefreshing, @unchecked Sendable {
    private let baseURL: URL
    private let tokenStore: TokenStore
    private let session: URLSession

    public init(baseURL: URL, tokenStore: TokenStore, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.tokenStore = tokenStore
        self.session = session
    }

    public func refresh() async -> Bool {
        guard let refreshToken = await tokenStore.refreshToken() else { return false }

        let url = baseURL.appendingPathComponent("/api/mobile/auth/refresh")
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        struct Body: Encodable { let refreshToken: String }
        guard let body = try? JSONEncoder().encode(Body(refreshToken: refreshToken)) else {
            return false
        }
        req.httpBody = body

        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                return false
            }
            let dec = JSONDecoder()
            dec.dateDecodingStrategy = .iso8601
            let tokens = try dec.decode(AuthTokens.self, from: data)
            await tokenStore.saveTokens(
                access: tokens.accessToken,
                refresh: tokens.refreshToken,
                expiresAt: tokens.expiresAt
            )
            return true
        } catch {
            return false
        }
    }
}
