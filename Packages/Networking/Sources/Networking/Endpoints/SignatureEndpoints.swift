import Foundation

public enum SignatureEndpoints {
    public static func tasteRecommendations(_ profile: TasteProfileRequest) throws -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/taste-profile/recommendations",
            method: .post,
            body: try JSONEncoder().encode(profile),
            requiresAuth: false
        )
    }

    public static func aiPrompts(_ request: AIPromptRequest) throws -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/ai/prompts",
            method: .post,
            body: try JSONEncoder().encode(request),
            requiresAuth: false
        )
    }
}
