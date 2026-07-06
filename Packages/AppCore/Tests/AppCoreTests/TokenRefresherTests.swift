import XCTest
@testable import AppCore
import Networking

final class TokenRefresherTests: XCTestCase {

    private actor Flag {
        private(set) var count = 0
        func bump() { count += 1 }
    }

    private func makeRefresher(tokenStore: TokenStore, flag: Flag) -> TokenRefresher {
        TokenRefresher(
            baseURL: URL(string: "https://example.test")!,
            tokenStore: tokenStore,
            session: RefresherMockURLProtocol.makeSession(),
            onAuthExpired: { await flag.bump() }
        )
    }

    /// A rejected refresh token (401) means the session is dead → onAuthExpired fires.
    func testRejectedRefreshTokenClearsSession() async {
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "expired", refresh: "badRefresh", expiresAt: nil)
        RefresherMockURLProtocol.stub = (status: 401, body: #"{"error":"invalid_refresh"}"#)
        let flag = Flag()

        let ok = await makeRefresher(tokenStore: store, flag: flag).refresh()

        XCTAssertFalse(ok)
        let count = await flag.count
        XCTAssertEqual(count, 1, "onAuthExpired must fire when the refresh token is rejected")
    }

    /// A transient server error (5xx) must NOT log the user out — they can retry.
    func testTransientFailureKeepsSession() async {
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "expired", refresh: "goodRefresh", expiresAt: nil)
        RefresherMockURLProtocol.stub = (status: 503, body: "{}")
        let flag = Flag()

        let ok = await makeRefresher(tokenStore: store, flag: flag).refresh()

        XCTAssertFalse(ok)
        let count = await flag.count
        XCTAssertEqual(count, 0, "onAuthExpired must NOT fire on a transient 5xx")
    }

    /// No refresh token at all → nothing to refresh with → session is dead.
    func testMissingRefreshTokenClearsSession() async {
        let store = InMemoryTokenStore()   // empty
        RefresherMockURLProtocol.stub = (status: 200, body: "{}")
        let flag = Flag()

        let ok = await makeRefresher(tokenStore: store, flag: flag).refresh()

        XCTAssertFalse(ok)
        let count = await flag.count
        XCTAssertEqual(count, 1)
    }

    /// A successful refresh returns true and never signs the user out.
    func testSuccessfulRefresh() async {
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "old", refresh: "goodRefresh", expiresAt: nil)
        RefresherMockURLProtocol.stub = (
            status: 200,
            body: #"{"accessToken":"new","refreshToken":"newR","expiresAt":"2999-01-01T00:00:00Z"}"#
        )
        let flag = Flag()

        let ok = await makeRefresher(tokenStore: store, flag: flag).refresh()

        XCTAssertTrue(ok)
        let newAccess = await store.accessToken()
        XCTAssertEqual(newAccess, "new")
        let count = await flag.count
        XCTAssertEqual(count, 0)
    }
}

final class RefresherMockURLProtocol: URLProtocol {
    nonisolated(unsafe) static var stub: (status: Int, body: String) = (200, "{}")

    static func makeSession() -> URLSession {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [RefresherMockURLProtocol.self]
        return URLSession(configuration: cfg)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: RefresherMockURLProtocol.stub.status,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(RefresherMockURLProtocol.stub.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
