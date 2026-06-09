import XCTest
@testable import Networking

final class APIEndpointTests: XCTestCase {
    func testEndpointBuildsCorrectURLRequest() throws {
        let base = URL(string: "https://api.delice.academy")!
        let endpoint = APIEndpoint(
            path: "/api/mobile/courses",
            method: .get,
            query: [URLQueryItem(name: "locale", value: "en")]
        )
        let req = try endpoint.urlRequest(baseURL: base)
        XCTAssertEqual(req.url?.absoluteString, "https://api.delice.academy/api/mobile/courses?locale=en")
        XCTAssertEqual(req.httpMethod, "GET")
    }

    func testEndpointEncodesJSONBody() throws {
        struct Body: Encodable { let email: String }
        let endpoint = APIEndpoint(
            path: "/api/mobile/auth/login",
            method: .post,
            body: try? JSONEncoder().encode(Body(email: "a@b.co"))
        )
        let req = try endpoint.urlRequest(baseURL: URL(string: "https://x")!)
        XCTAssertEqual(req.httpMethod, "POST")
        XCTAssertEqual(req.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertNotNil(req.httpBody)
    }
}
