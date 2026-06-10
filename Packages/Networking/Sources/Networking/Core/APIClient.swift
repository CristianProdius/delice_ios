import Foundation

public protocol APIClientProtocol: Sendable {
    func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
    func sendVoid(_ endpoint: APIEndpoint) async throws
}

public final class APIClient: APIClientProtocol, @unchecked Sendable {
    public let baseURL: URL
    private let session: URLSession
    private let tokenStore: TokenStore
    private let tokenRefresher: AuthRefreshing?
    private let decoder: JSONDecoder

    public init(baseURL: URL,
                session: URLSession = .shared,
                tokenStore: TokenStore,
                tokenRefresher: AuthRefreshing? = nil) {
        self.baseURL = baseURL
        self.session = session
        self.tokenStore = tokenStore
        self.tokenRefresher = tokenRefresher
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let data = try await rawSend(endpoint, isRetry: false)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(String(describing: error))
        }
    }

    public func sendVoid(_ endpoint: APIEndpoint) async throws {
        _ = try await rawSend(endpoint, isRetry: false)
    }

    private func rawSend(_ endpoint: APIEndpoint, isRetry: Bool) async throws -> Data {
        var req = try endpoint.urlRequest(baseURL: baseURL)
        if endpoint.requiresAuth, let token = await tokenStore.accessToken() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: req)
        } catch let urlErr as URLError where urlErr.code == .cancelled {
            throw APIError.cancelled
        } catch {
            throw APIError.transport(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.transport("Non-HTTP response")
        }

        switch http.statusCode {
        case 200..<300:
            return data
        case 401:
            // Try refresh-and-retry once, but only if auth was required AND not already a retry.
            if endpoint.requiresAuth, !isRetry, let refresher = tokenRefresher {
                let refreshed = await refresher.refresh()
                if refreshed {
                    return try await rawSend(endpoint, isRetry: true)
                }
            }
            throw APIError.unauthorized
        case 403:
            let body = decodeErrorBody(data)
            throw APIError.forbidden(code: body.error, message: body.message)
        default:
            let body = decodeErrorBody(data)
            throw APIError.server(
                code: body.error,
                message: body.message ?? String(data: data, encoding: .utf8),
                status: http.statusCode
            )
        }
    }

    private func decodeErrorBody(_ data: Data) -> APIErrorBody {
        (try? decoder.decode(APIErrorBody.self, from: data)) ?? APIErrorBody(error: nil, message: nil)
    }
}
