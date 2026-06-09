import XCTest
@testable import LessonsFeature
import Networking

final class QuizViewModelTests: XCTestCase {
    private func makeQuiz() -> LessonQuiz {
        LessonQuiz(enabled: true, title: "T", passingScore: 80, questions: [
            QuizQuestion(id: "q1", prompt: "Single?", questionType: .single,
                         options: [QuizOption(id: "a", label: "A", isCorrect: true),
                                   QuizOption(id: "b", label: "B", isCorrect: false)],
                         explanation: nil),
            QuizQuestion(id: "q2", prompt: "Multi?", questionType: .multiple,
                         options: [QuizOption(id: "a", label: "A", isCorrect: true),
                                   QuizOption(id: "b", label: "B", isCorrect: true),
                                   QuizOption(id: "c", label: "C", isCorrect: false)],
                         explanation: nil)
        ])
    }

    @MainActor
    func testSingleChoiceScoring() {
        let vm = QuizViewModel(quiz: makeQuiz())
        vm.select(questionId: "q1", optionId: "a")
        vm.select(questionId: "q2", optionId: "a")
        vm.select(questionId: "q2", optionId: "b")
        vm.submit()
        XCTAssertEqual(vm.score, 100)
        XCTAssertTrue(vm.didPass)
    }

    @MainActor
    func testPartialMultiFails() {
        let vm = QuizViewModel(quiz: makeQuiz())
        vm.select(questionId: "q1", optionId: "a")
        vm.select(questionId: "q2", optionId: "a") // missing "b"
        vm.submit()
        XCTAssertEqual(vm.score, 50)
        XCTAssertFalse(vm.didPass) // 50 < 80
    }

    @MainActor
    func testRetryResets() {
        let vm = QuizViewModel(quiz: makeQuiz())
        vm.select(questionId: "q1", optionId: "b")
        vm.submit()
        vm.retry()
        XCTAssertFalse(vm.isSubmitted)
        XCTAssertEqual(vm.score, 0)
    }

    @MainActor
    func testSingleChoiceReplacesPreviousSelection() {
        let vm = QuizViewModel(quiz: makeQuiz())
        vm.select(questionId: "q1", optionId: "b")
        vm.select(questionId: "q1", optionId: "a")
        XCTAssertEqual(vm.selections["q1"], Set(["a"]))
    }
}
