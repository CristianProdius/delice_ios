import XCTest
@testable import Networking

final class RealBackendTests: XCTestCase {

    override func setUp() {
        super.setUp()
        StubProtocol.queue = []
        StubProtocol.lastRequest = nil
    }

    // MARK: - Test fixtures

    private func makeSession() -> URLSession {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [StubProtocol.self]
        return URLSession(configuration: cfg)
    }

    @MainActor
    func testLoginDecodesSession() async throws {
        StubProtocol.queue = [
            StubResponse(status: 200, body: """
            {
              "user": {"id":"u1","email":"a@b.co","name":"Test","firstName":"Test","lastName":null,"image":null,"role":"student","locale":"en"},
              "tokens": {"accessToken":"acc","refreshToken":"ref","expiresAt":"2026-06-09T20:00:00Z"}
            }
            """)
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store)
        let endpoint = try AuthEndpoints.login(LoginRequest(email: "a@b.co", password: "pw12345678"))
        let result: AuthSession = try await client.send(endpoint)
        XCTAssertEqual(result.user.email, "a@b.co")
        XCTAssertEqual(result.tokens.accessToken, "acc")
    }

    @MainActor
    func testRefreshOn401RetriesAndSucceeds() async throws {
        StubProtocol.queue = [
            // 1. Original /me request fails with 401
            StubResponse(status: 401, body: #"{"error":"token_expired","message":"expired"}"#),
            // 2. Refresher's POST /auth/refresh succeeds with new tokens
            StubResponse(status: 200, body: #"{"accessToken":"new","refreshToken":"newRefresh","expiresAt":"2026-06-09T20:00:00Z"}"#),
            // 3. Retried /me request now succeeds
            StubResponse(status: 200, body: #"{"id":"u1","email":"a@b.co","name":"Test","firstName":"Test","lastName":null,"image":null,"role":"student","locale":"en"}"#)
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "old", refresh: "oldRefresh", expiresAt: nil)
        let refresher = TestRefresher(baseURL: URL(string: "https://api.test")!, tokenStore: store, session: session)
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store, tokenRefresher: refresher)
        let user: User = try await client.send(AuthEndpoints.me())
        XCTAssertEqual(user.id, "u1")
        let access = await store.accessToken()
        XCTAssertEqual(access, "new")
    }

    @MainActor
    func testRefreshOn401FailsWhenRefresherCantRefresh() async {
        StubProtocol.queue = [
            StubResponse(status: 401, body: #"{"error":"token_expired"}"#),
            StubResponse(status: 401, body: #"{"error":"refresh_expired","message":"refresh expired"}"#)
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "old", refresh: "oldRefresh", expiresAt: nil)
        let refresher = TestRefresher(baseURL: URL(string: "https://api.test")!, tokenStore: store, session: session)
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store, tokenRefresher: refresher)
        do {
            let _: User = try await client.send(AuthEndpoints.me())
            XCTFail("expected unauthorized")
        } catch APIError.unauthorized {
            // expected
        } catch {
            XCTFail("unexpected error: \(error)")
        }
    }

    @MainActor
    func testForbiddenLessonReportsNotEnrolled() async {
        StubProtocol.queue = [
            StubResponse(status: 403, body: #"{"error":"not_enrolled","message":"Enroll to view this lesson"}"#)
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "tok", refresh: nil, expiresAt: nil)
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store)
        do {
            let _: LessonDetail = try await client.send(LessonEndpoints.lesson(courseId: "c", lessonId: "l", locale: "en"))
            XCTFail("expected forbidden")
        } catch APIError.forbidden(let code, let message) {
            XCTAssertEqual(code, "not_enrolled")
            XCTAssertEqual(message, "Enroll to view this lesson")
        } catch {
            XCTFail("unexpected error: \(error)")
        }
    }

    @MainActor
    func testCourseListDecodes() async throws {
        StubProtocol.queue = [
            StubResponse(status: 200, body: """
            [{
              "id":"c1","title":"Bean to Bar","slug":"bean-to-bar","shortDescription":"Intro","price":199,
              "courseType":"course","skillLevel":"beginner","imageURL":"https://cdn/x.jpg","chapterCount":4,"lessonCount":12,"duration":"6h"
            }]
            """)
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store)
        let courses: [CourseSummary] = try await client.send(CatalogEndpoints.courses(locale: "en"))
        XCTAssertEqual(courses.count, 1)
        XCTAssertEqual(courses[0].slug, "bean-to-bar")
    }

    @MainActor
    func testProgressUpdateUsesPostAndSendsBody() async throws {
        StubProtocol.queue = [
            StubResponse(status: 204, body: "")
        ]
        let session = makeSession()
        let store = InMemoryTokenStore()
        await store.saveTokens(access: "tok", refresh: nil, expiresAt: nil)
        let client = APIClient(baseURL: URL(string: "https://api.test")!, session: session, tokenStore: store)
        try await client.sendVoid(try LessonEndpoints.upsertProgress(
            ProgressUpsert(cmsCourseId: "c", cmsLessonId: "l", completed: false, lastPositionSeconds: 30, progressPercent: 25)
        ))
        XCTAssertEqual(StubProtocol.lastRequest?.httpMethod, "POST")
        XCTAssertEqual(StubProtocol.lastRequest?.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertEqual(StubProtocol.lastRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer tok")
    }
}

// MARK: - Stub URLProtocol

final class StubResponse {
    let status: Int
    let body: String
    init(status: Int, body: String) { self.status = status; self.body = body }
}

final class StubProtocol: URLProtocol {
    nonisolated(unsafe) static var queue: [StubResponse] = []
    nonisolated(unsafe) static var lastRequest: URLRequest?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        Self.lastRequest = request
        let next = Self.queue.isEmpty
            ? StubResponse(status: 500, body: "{}")
            : Self.queue.removeFirst()
        let http = HTTPURLResponse(
            url: request.url!,
            statusCode: next.status,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: http, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(next.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

/// Lightweight refresher used in tests — mirrors `TokenRefresher`'s logic but
/// lives in the Networking test target so we don't pull AppCore as a test
/// dependency. POSTs `/api/mobile/auth/refresh`, decodes `AuthTokens`, and
/// persists them to the store.
final class TestRefresher: AuthRefreshing, @unchecked Sendable {
    let baseURL: URL
    let tokenStore: TokenStore
    let session: URLSession

    init(baseURL: URL, tokenStore: TokenStore, session: URLSession) {
        self.baseURL = baseURL
        self.tokenStore = tokenStore
        self.session = session
    }

    func refresh() async -> Bool {
        guard let refresh = await tokenStore.refreshToken() else { return false }
        var req = URLRequest(url: baseURL.appendingPathComponent("/api/mobile/auth/refresh"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        struct Body: Encodable { let refreshToken: String }
        req.httpBody = try? JSONEncoder().encode(Body(refreshToken: refresh))
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return false }
            let dec = JSONDecoder()
            dec.dateDecodingStrategy = .iso8601
            let tokens = try dec.decode(AuthTokens.self, from: data)
            await tokenStore.saveTokens(access: tokens.accessToken, refresh: tokens.refreshToken, expiresAt: tokens.expiresAt)
            return true
        } catch {
            return false
        }
    }
}
