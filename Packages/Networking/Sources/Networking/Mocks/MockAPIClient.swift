import Foundation

public final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    public var simulatedLatency: TimeInterval = 0.25
    public var failNextRequest: APIError?
    public init() {}

    public func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        if let err = failNextRequest { failNextRequest = nil; throw err }
        try await Task.sleep(nanoseconds: UInt64(simulatedLatency * 1_000_000_000))
        let value: Any
        switch (endpoint.path, endpoint.method) {
        case ("/api/mobile/auth/login", .post),
             ("/api/mobile/auth/register", .post),
             ("/api/mobile/auth/apple", .post),
             ("/api/mobile/auth/google", .post):
            value = Fixtures.session
        case ("/api/mobile/auth/me", _):
            value = Fixtures.user
        case ("/api/mobile/dashboard/courses", _):
            value = Fixtures.enrolledCourses
        case let (path, _) where path == "/api/mobile/courses":
            value = Fixtures.courseSummaries
        case let (path, _) where path.hasPrefix("/api/mobile/courses/") && path.split(separator: "/").count == 4:
            let slug = String(path.split(separator: "/").last!)
            value = Fixtures.courseDetail(slug: slug)
        case let (path, _) where path == "/api/mobile/products":
            value = Fixtures.productSummaries
        case let (path, _) where path.hasPrefix("/api/mobile/products/") && path.split(separator: "/").count == 4:
            let slug = String(path.split(separator: "/").last!)
            value = Fixtures.productDetail(slug: slug)
        case let (path, _) where path.contains("/lessons/"):
            let parts = path.split(separator: "/")
            value = Fixtures.lessonDetail(id: String(parts.last!), courseId: String(parts[parts.count - 3]))
        default:
            throw APIError.http(status: 404, body: "Mock route missing: \(endpoint.path)")
        }
        guard let typed = value as? T else {
            throw APIError.decoding("MockAPIClient: cannot cast \(type(of: value)) to \(T.self) for \(endpoint.path)")
        }
        return typed
    }

    public func sendVoid(_ endpoint: APIEndpoint) async throws {
        if let err = failNextRequest { failNextRequest = nil; throw err }
        try await Task.sleep(nanoseconds: UInt64(simulatedLatency * 1_000_000_000))
    }
}
