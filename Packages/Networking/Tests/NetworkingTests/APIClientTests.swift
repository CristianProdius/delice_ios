import XCTest
@testable import Networking

final class APIClientTests: XCTestCase {
    func testClientDecodesSuccessfulJSON() async throws {
        let session = MockURLProtocol.makeSession()
        MockURLProtocol.stub = (status: 200, body: #"{"id":"abc","name":"Test"}"#)
        let client = APIClient(baseURL: URL(string: "https://x.test")!, session: session, tokenStore: InMemoryTokenStore())
        struct Out: Decodable { let id, name: String }
        let out: Out = try await client.send(APIEndpoint(path: "/anything", requiresAuth: false))
        XCTAssertEqual(out.id, "abc")
        XCTAssertEqual(out.name, "Test")
    }

    func testClientThrowsUnauthorizedOn401() async {
        let session = MockURLProtocol.makeSession()
        MockURLProtocol.stub = (status: 401, body: "{}")
        let client = APIClient(baseURL: URL(string: "https://x.test")!, session: session, tokenStore: InMemoryTokenStore())
        struct Out: Decodable {}
        do {
            let _: Out = try await client.send(APIEndpoint(path: "/x", requiresAuth: false))
            XCTFail("expected throw")
        } catch APIError.unauthorized {
            // expected
        } catch {
            XCTFail("unexpected error: \(error)")
        }
    }

    func testClientAttachesBearerWhenRequired() async throws {
        let session = MockURLProtocol.makeSession()
        MockURLProtocol.stub = (status: 200, body: "{}")
        MockURLProtocol.lastRequest = nil
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "tkn", refresh: nil, expiresAt: nil)
        let client = APIClient(baseURL: URL(string: "https://x.test")!, session: session, tokenStore: store)
        struct Out: Decodable {}
        let _: Out = try await client.send(APIEndpoint(path: "/x", requiresAuth: true))
        XCTAssertEqual(MockURLProtocol.lastRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer tkn")
    }
}

final class MockURLProtocol: URLProtocol {
    nonisolated(unsafe) static var stub: (status: Int, body: String) = (200, "{}")
    nonisolated(unsafe) static var lastRequest: URLRequest?

    static func makeSession() -> URLSession {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: cfg)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        MockURLProtocol.lastRequest = request
        let resp = HTTPURLResponse(
            url: request.url!,
            statusCode: MockURLProtocol.stub.status,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: resp, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(MockURLProtocol.stub.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
