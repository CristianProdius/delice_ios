import XCTest
import Networking
@testable import AIAssistantFeature

final class AIChatViewModelTests: XCTestCase {
    @MainActor
    func testSendAppendsUserThenAssistantMessage() async {
        let vm = AIChatViewModel(service: StaticAIService(reply: "Try a 31°C finish for dark chocolate."))
        XCTAssertEqual(vm.messages.count, 1) // welcome message
        vm.input = "Tell me about Madagascar cocoa"
        await vm.sendMessage()
        XCTAssertEqual(vm.messages.count, 3) // welcome + user + assistant
        XCTAssertEqual(vm.messages[1].role, .user)
        XCTAssertEqual(vm.messages[2].role, .assistant)
        XCTAssertEqual(vm.input, "")
    }

    @MainActor
    func testEmptyMessageIsIgnored() async {
        let vm = AIChatViewModel(service: StaticAIService())
        vm.input = "   "
        await vm.sendMessage()
        XCTAssertEqual(vm.messages.count, 1) // unchanged
    }

    @MainActor
    func testStarterPromptSendsThroughExistingChatFlow() async {
        let service = RecordingAIService(reply: "Use a 2:1 chocolate to cream ratio.")
        let vm = AIChatViewModel(service: service)
        let prompt = AIStarterPrompt(
            id: "ganache",
            title: "Fix ganache",
            message: "Why did my ganache split?",
            systemImage: "drop.fill"
        )

        await vm.sendStarterPrompt(prompt)

        XCTAssertEqual(service.sentMessages, ["Why did my ganache split?"])
        XCTAssertEqual(vm.messages.count, 3)
        XCTAssertEqual(vm.messages[1].role, .user)
        XCTAssertEqual(vm.messages[1].text, "Why did my ganache split?")
        XCTAssertEqual(vm.messages[2].role, .assistant)
        XCTAssertEqual(vm.input, "")
    }

    @MainActor
    func testSendMessagePassesOnlyPreviousConversationAsHistory() async {
        let service = RecordingAIService(reply: "Practice one controlled tempering batch first.")
        let vm = AIChatViewModel(service: service)
        vm.input = "What should I practice today?"

        await vm.sendMessage()

        XCTAssertEqual(service.sentMessages, ["What should I practice today?"])
        XCTAssertEqual(service.sentHistories.count, 1)
        XCTAssertEqual(service.sentHistories[0].count, 1)
        XCTAssertEqual(service.sentHistories[0][0].role, .assistant)
        XCTAssertFalse(service.sentHistories[0].contains { $0.text == "What should I practice today?" })
    }

    @MainActor
    func testLoadsContextualStarterPrompts() async {
        let vm = AIChatViewModel(
            service: StaticAIService(),
            promptService: AIPromptService(api: MockAPIClient()),
            context: .course(courseSlug: "bean-to-bar"),
            locale: "en"
        )

        await vm.loadContextualPrompts()

        XCTAssertEqual(vm.visibleStarterPrompts.first?.id, "course-fit")
        XCTAssertEqual(vm.visibleStarterPrompts.first?.message, "Is Bean to Bar Fundamentals right for a beginner?")
    }

    @MainActor
    func testAPIAIServiceSendsMessageHistoryAndContextToBackend() async throws {
        let api = MockAPIClient()
        api.simulatedLatency = 0
        let service = APIAIService(
            api: api,
            context: .course(courseSlug: "bean-to-bar"),
            locale: "en"
        )
        let reply = try await service.send(
            message: "What should I practice first?",
            history: [
                AIChatMessage(role: .assistant, text: "Bonjour."),
                AIChatMessage(role: .user, text: "I am starting Bean to Bar.")
            ]
        )

        XCTAssertEqual(reply, "Start Bean to Bar Fundamentals with one focused tempering practice block.")
        XCTAssertEqual(api.lastEndpoint?.path, "/api/mobile/ai/reply")
    }
}

private final class RecordingAIService: AIServicing, @unchecked Sendable {
    private let reply: String
    private(set) var sentMessages: [String] = []
    private(set) var sentHistories: [[AIChatMessage]] = []

    init(reply: String) {
        self.reply = reply
    }

    func send(message: String, history: [AIChatMessage]) async throws -> String {
        sentMessages.append(message)
        sentHistories.append(history)
        return reply
    }
}

private final class StaticAIService: AIServicing, @unchecked Sendable {
    private let reply: String

    init(reply: String = "Use one focused practice block before moving on.") {
        self.reply = reply
    }

    func send(message: String, history: [AIChatMessage]) async throws -> String {
        reply
    }
}
