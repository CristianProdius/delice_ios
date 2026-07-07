import Foundation
import Observation
import DesignSystem
import Networking

public struct AIStarterPrompt: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let message: String
    public let systemImage: String

    public init(id: String, title: String, message: String, systemImage: String) {
        self.id = id
        self.title = title
        self.message = message
        self.systemImage = systemImage
    }
}

@MainActor
@Observable
public final class AIChatViewModel {
    public private(set) var messages: [AIChatMessage] = []
    public var input: String = ""
    public private(set) var isThinking: Bool = false
    public var errorMessage: String?
    public let starterPrompts: [AIStarterPrompt]
    public private(set) var contextualPrompts: [AIStarterPrompt] = []

    private let service: AIServicing
    private let promptService: AIPromptServicing?
    private let context: AIContext
    private let locale: String

    public init(service: AIServicing,
                starterPrompts: [AIStarterPrompt]? = nil,
                promptService: AIPromptServicing? = nil,
                context: AIContext = .dashboard,
                locale: String = "en") {
        self.service = service
        self.starterPrompts = starterPrompts ?? Self.defaultStarterPrompts
        self.promptService = promptService
        self.context = context
        self.locale = locale
        // Seed welcome message
        messages = [
            AIChatMessage(role: .assistant,
                          text: appString(localized: "ai.welcome",
                                       defaultValue: "Bonjour! I'm your Délice chocolate companion. Ask me about recipes, tempering, origins — anything chocolate."))
        ]
    }

    public var shouldShowStarterPrompts: Bool {
        !messages.contains { $0.role == .user }
    }

    public var visibleStarterPrompts: [AIStarterPrompt] {
        contextualPrompts.isEmpty ? starterPrompts : contextualPrompts
    }

    public static var defaultStarterPrompts: [AIStarterPrompt] {
        [
            AIStarterPrompt(
                id: "choose-course",
                title: appString(localized: "ai.prompt.chooseCourse", defaultValue: "Choose a course"),
                message: appString(localized: "ai.prompt.chooseCourseMessage",
                                defaultValue: "I am new to chocolate. Which Délice course should I start with?"),
                systemImage: "graduationcap.fill"
            ),
            AIStarterPrompt(
                id: "tempering-help",
                title: appString(localized: "ai.prompt.tempering", defaultValue: "Fix tempering"),
                message: appString(localized: "ai.prompt.temperingMessage",
                                defaultValue: "My chocolate is dull after tempering. What should I check first?"),
                systemImage: "thermometer.medium"
            ),
            AIStarterPrompt(
                id: "shop-pairing",
                title: appString(localized: "ai.prompt.shopPairing", defaultValue: "Find a pairing"),
                message: appString(localized: "ai.prompt.shopPairingMessage",
                                defaultValue: "Help me choose a chocolate pairing for berries and coffee."),
                systemImage: "bag.fill"
            )
        ]
    }

    public func sendStarterPrompt(_ prompt: AIStarterPrompt) async {
        input = prompt.message
        await sendMessage()
    }

    public func loadContextualPrompts() async {
        guard let promptService else { return }

        do {
            contextualPrompts = try await promptService
                .suggestions(context: context, locale: locale)
                .map { suggestion in
                    AIStarterPrompt(
                        id: suggestion.id,
                        title: suggestion.title,
                        message: suggestion.prompt,
                        systemImage: "sparkles"
                    )
                }
        } catch {
            if contextualPrompts.isEmpty {
                contextualPrompts = []
            }
        }
    }

    public func sendMessage() async {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }

        let previousMessages = messages
        let userMessage = AIChatMessage(role: .user, text: trimmed)
        messages.append(userMessage)
        input = ""
        isThinking = true
        errorMessage = nil
        defer { isThinking = false }

        do {
            let reply = try await service.send(message: trimmed, history: previousMessages)
            messages.append(AIChatMessage(role: .assistant, text: reply))
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "The assistant is taking a break. Try again in a moment."
        }
    }
}
