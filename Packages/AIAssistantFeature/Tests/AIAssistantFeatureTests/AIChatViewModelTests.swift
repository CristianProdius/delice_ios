import XCTest
@testable import AIAssistantFeature

final class AIChatViewModelTests: XCTestCase {
    @MainActor
    func testSendAppendsUserThenAssistantMessage() async {
        let vm = AIChatViewModel(service: MockAIService())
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
        let vm = AIChatViewModel(service: MockAIService())
        vm.input = "   "
        await vm.sendMessage()
        XCTAssertEqual(vm.messages.count, 1) // unchanged
    }
}
