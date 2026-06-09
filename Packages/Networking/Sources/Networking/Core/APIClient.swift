import Foundation

public protocol APIClientProtocol: Sendable {
    func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
    func sendVoid(_ endpoint: APIEndpoint) async throws
}

public final class APIClient: APIClientProtocol, @unchecked Sendable {
    public let baseURL: URL
    private let session: URLSession
    private let tokenStore: TokenStore
    private let decoder: JSONDecoder

    public init(baseURL: URL, session: URLSession = .shared, tokenStore: TokenStore) {
        self.baseURL = baseURL
        self.session = session
        self.tokenStore = tokenStore
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let data = try await rawSend(endpoint)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(String(describing: error))
        }
    }

    public func sendVoid(_ endpoint: APIEndpoint) async throws {
        _ = try await rawSend(endpoint)
    }

    private func rawSend(_ endpoint: APIEndpoint) async throws -> Data {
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
        case 200..<300: return data
        case 401:       throw APIError.unauthorized
        default:        throw APIError.http(status: http.statusCode, body: String(data: data, encoding: .utf8))
        }
    }
}
