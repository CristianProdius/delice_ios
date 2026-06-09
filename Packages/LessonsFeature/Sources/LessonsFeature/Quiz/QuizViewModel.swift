import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class QuizViewModel {
    public let quiz: LessonQuiz
    public private(set) var selections: [String: Set<String>] = [:]
    public private(set) var isSubmitted: Bool = false
    public private(set) var score: Int = 0

    public var didPass: Bool { isSubmitted && score >= quiz.passingScore }

    public init(quiz: LessonQuiz) { self.quiz = quiz }

    public func select(questionId: String, optionId: String) {
        guard let q = quiz.questions.first(where: { $0.id == questionId }) else { return }
        var current = selections[questionId] ?? []
        switch q.questionType {
        case .single:
            current = [optionId]
        case .multiple:
            if current.contains(optionId) { current.remove(optionId) }
            else { current.insert(optionId) }
        }
        selections[questionId] = current
    }

    public func submit() {
        guard !quiz.questions.isEmpty else { return }
        var correct = 0
        for q in quiz.questions {
            let chosen = selections[q.id] ?? []
            let expected = Set(q.options.filter(\.isCorrect).map(\.id))
            if chosen == expected { correct += 1 }
        }
        let pct = (Double(correct) / Double(quiz.questions.count)) * 100
        score = Int(pct.rounded())
        isSubmitted = true
    }

    public func retry() {
        selections = [:]
        isSubmitted = false
        score = 0
    }

    public func isCorrect(questionId: String) -> Bool {
        guard let q = quiz.questions.first(where: { $0.id == questionId }) else { return false }
        let chosen = selections[questionId] ?? []
        let expected = Set(q.options.filter(\.isCorrect).map(\.id))
        return chosen == expected
    }
}
