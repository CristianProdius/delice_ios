import Foundation

public final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    public var simulatedLatency: TimeInterval = 0.25
    public var failNextRequest: APIError?
    public private(set) var lastEndpoint: APIEndpoint?
    public init() {}

    public func send<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        lastEndpoint = endpoint
        if let err = failNextRequest { failNextRequest = nil; throw err }
        try await Task.sleep(nanoseconds: UInt64(simulatedLatency * 1_000_000_000))
        let value: Any
        switch (endpoint.path, endpoint.method) {
        case ("/api/mobile/auth/login", .post):
            value = AuthSession(
                user: Self.userFromLogin(body: endpoint.body),
                tokens: Fixtures.tokens
            )
        case ("/api/mobile/auth/register", .post):
            value = AuthSession(
                user: Self.userFromRegister(body: endpoint.body),
                tokens: Fixtures.tokens
            )
        case ("/api/mobile/auth/apple", .post):
            value = AuthSession(
                user: Self.userFromApple(body: endpoint.body),
                tokens: Fixtures.tokens
            )
        case ("/api/mobile/auth/google", .post):
            value = Fixtures.session
        case ("/api/mobile/auth/me", _):
            value = Fixtures.user
        case ("/api/mobile/dashboard/courses", _):
            value = Fixtures.enrolledCourses
        case ("/api/mobile/posts", _):
            value = Fixtures.blogPosts
        case let (path, _) where path.hasPrefix("/api/mobile/posts/") && path.split(separator: "/").count == 4:
            let slug = String(path.split(separator: "/").last!)
            value = Fixtures.blogDetail(slug: slug)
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
        case ("/api/mobile/taste-profile/recommendations", .post):
            let profile = try Self.decodeBody(TasteProfileRequest.self, from: endpoint.body)
            value = Fixtures.tasteRecommendations(profile: profile)
        case ("/api/mobile/ai/prompts", .post):
            let request = try Self.decodeBody(AIPromptRequest.self, from: endpoint.body)
            value = Fixtures.aiPrompts(context: request.context)
        case ("/api/mobile/ai/reply", .post):
            let request = try Self.decodeBody(AIReplyRequest.self, from: endpoint.body)
            value = Fixtures.aiReply(request: request)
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
        lastEndpoint = endpoint
        if let err = failNextRequest { failNextRequest = nil; throw err }
        try await Task.sleep(nanoseconds: UInt64(simulatedLatency * 1_000_000_000))
    }

    // MARK: - Echo helpers (so the mock signed-in user reflects what you typed)

    private static func userFromLogin(body: Data?) -> User {
        guard let body, let req = try? JSONDecoder().decode(LoginRequest.self, from: body) else {
            return Fixtures.user
        }
        let firstName = derivedFirstName(from: req.email)
        return User(
            id: "mock-\(req.email.hashValue)",
            email: req.email,
            name: firstName,
            firstName: firstName,
            lastName: nil,
            image: nil,
            role: "student",
            locale: "en"
        )
    }

    private static func userFromRegister(body: Data?) -> User {
        guard let body, let req = try? JSONDecoder().decode(RegisterRequest.self, from: body) else {
            return Fixtures.user
        }
        let firstName = req.firstName?.nilIfEmpty ?? derivedFirstName(from: req.email)
        let lastName = req.lastName?.nilIfEmpty
        let fullName = [firstName, lastName].compactMap { $0 }.joined(separator: " ").nilIfEmpty
        return User(
            id: "mock-\(req.email.hashValue)",
            email: req.email,
            name: fullName,
            firstName: firstName,
            lastName: lastName,
            image: nil,
            role: "student",
            locale: "en"
        )
    }

    private static func userFromApple(body: Data?) -> User {
        guard let body, let req = try? JSONDecoder().decode(AppleLoginRequest.self, from: body) else {
            return Fixtures.user
        }
        let email = req.email ?? "apple-user@privaterelay.appleid.com"
        let firstName = req.firstName?.nilIfEmpty ?? derivedFirstName(from: email)
        let lastName = req.lastName?.nilIfEmpty
        let fullName = [firstName, lastName].compactMap { $0 }.joined(separator: " ").nilIfEmpty
        return User(
            id: "mock-apple-\(email.hashValue)",
            email: email,
            name: fullName,
            firstName: firstName,
            lastName: lastName,
            image: nil,
            role: "student",
            locale: "en"
        )
    }

    /// Convert an email like "john.smith@example.com" into a display first name "John".
    private static func derivedFirstName(from email: String) -> String {
        let local = email.split(separator: "@").first.map(String.init) ?? email
        let firstChunk = local.split(whereSeparator: { ".-_+".contains($0) }).first.map(String.init) ?? local
        let trimmed = firstChunk.filter { $0.isLetter }
        guard !trimmed.isEmpty else { return "Friend" }
        return trimmed.prefix(1).uppercased() + trimmed.dropFirst().lowercased()
    }

    private static func decodeBody<T: Decodable>(_ type: T.Type, from body: Data?) throws -> T {
        guard let body else {
            throw APIError.decoding("MockAPIClient: missing body for \(T.self)")
        }
        return try JSONDecoder().decode(type, from: body)
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
