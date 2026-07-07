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

    func testTasteProfileRecommendationEndpointEncodesProfile() throws {
        let profile = TasteProfileRequest(
            goal: .learn,
            skillLevel: .beginner,
            flavors: [.dark, .fruit],
            allergensToAvoid: ["milk"],
            locale: "ro"
        )
        let endpoint = try SignatureEndpoints.tasteRecommendations(profile)
        let request = try endpoint.urlRequest(baseURL: URL(string: "https://api.delice.academy")!)

        XCTAssertEqual(request.url?.absoluteString, "https://api.delice.academy/api/mobile/taste-profile/recommendations")
        XCTAssertEqual(request.httpMethod, "POST")
        let body = try XCTUnwrap(request.httpBody)
        let decoded = try JSONDecoder().decode(TasteProfileRequest.self, from: body)
        XCTAssertEqual(decoded, profile)
    }

    func testAIPromptEndpointEncodesContext() throws {
        let endpoint = try SignatureEndpoints.aiPrompts(
            AIPromptRequest(context: .course(courseSlug: "bean-to-bar"), locale: "en")
        )
        let request = try endpoint.urlRequest(baseURL: URL(string: "https://api.delice.academy")!)

        XCTAssertEqual(request.url?.absoluteString, "https://api.delice.academy/api/mobile/ai/prompts")
        XCTAssertEqual(request.httpMethod, "POST")
        let body = try XCTUnwrap(request.httpBody)
        let decoded = try JSONDecoder().decode(AIPromptRequest.self, from: body)
        XCTAssertEqual(decoded.context, .course(courseSlug: "bean-to-bar"))
    }

    func testAIReplyEndpointEncodesMessageHistoryAndContext() throws {
        let request = AIReplyRequest(
            message: "What should I practice first?",
            history: [
                AIReplyHistoryMessage(role: .assistant, text: "Bonjour."),
                AIReplyHistoryMessage(role: .user, text: "I am starting Bean to Bar.")
            ],
            context: .course(courseSlug: "bean-to-bar"),
            locale: "en"
        )
        let endpoint = try SignatureEndpoints.aiReply(request)
        let urlRequest = try endpoint.urlRequest(baseURL: URL(string: "https://api.delice.academy")!)

        XCTAssertEqual(urlRequest.url?.absoluteString, "https://api.delice.academy/api/mobile/ai/reply")
        XCTAssertEqual(urlRequest.httpMethod, "POST")
        let body = try XCTUnwrap(urlRequest.httpBody)
        let decoded = try JSONDecoder().decode(AIReplyRequest.self, from: body)
        XCTAssertEqual(decoded, request)
    }
}
