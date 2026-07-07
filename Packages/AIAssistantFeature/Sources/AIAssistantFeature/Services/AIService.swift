import Foundation
import Networking

public protocol AIServicing: Sendable {
    func send(message: String, history: [AIChatMessage]) async throws -> String
}

public final class APIAIService: AIServicing, @unchecked Sendable {
    private let api: APIClientProtocol
    private let context: AIContext
    private let locale: String

    public init(api: APIClientProtocol, context: AIContext = .dashboard, locale: String = "en") {
        self.api = api
        self.context = context
        self.locale = locale
    }

    public func send(message: String, history: [AIChatMessage]) async throws -> String {
        let request = AIReplyRequest(
            message: message,
            history: history.map { chatMessage in
                AIReplyHistoryMessage(
                    role: chatMessage.role == .user ? .user : .assistant,
                    text: chatMessage.text
                )
            },
            context: context,
            locale: locale
        )
        let endpoint = try SignatureEndpoints.aiReply(request)
        let response: AIReplyResponse = try await api.send(endpoint)
        return response.reply
    }
}
