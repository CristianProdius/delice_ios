import Foundation
import Networking

public protocol AIPromptServicing: Sendable {
    func suggestions(context: AIContext, locale: String) async throws -> [AIPromptSuggestion]
}

public final class AIPromptService: AIPromptServicing, @unchecked Sendable {
    private let api: APIClientProtocol

    public init(api: APIClientProtocol) {
        self.api = api
    }

    public func suggestions(context: AIContext, locale: String) async throws -> [AIPromptSuggestion] {
        let response: AIPromptResponse = try await api.send(
            try SignatureEndpoints.aiPrompts(AIPromptRequest(context: context, locale: locale))
        )
        return response.suggestions
    }
}
