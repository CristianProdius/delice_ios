import Foundation
import Observation

@MainActor
@Observable
public final class AIChatViewModel {
    public private(set) var messages: [AIChatMessage] = []
    public var input: String = ""
    public private(set) var isThinking: Bool = false
    public var errorMessage: String?

    private let service: AIServicing

    public init(service: AIServicing) {
        self.service = service
        // Seed welcome message
        messages = [
            AIChatMessage(role: .assistant,
                          text: String(localized: "ai.welcome",
                                       defaultValue: "Bonjour! I'm your Délice chocolate companion. Ask me about recipes, tempering, origins — anything chocolate."))
        ]
    }

    public func sendMessage() async {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }

        let userMessage = AIChatMessage(role: .user, text: trimmed)
        messages.append(userMessage)
        input = ""
        isThinking = true
        errorMessage = nil
        defer { isThinking = false }

        do {
            let reply = try await service.send(message: trimmed, history: messages)
            messages.append(AIChatMessage(role: .assistant, text: reply))
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "The assistant is taking a break. Try again in a moment."
        }
    }
}
