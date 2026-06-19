import Foundation

public struct LessonDetail: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let courseId: String
    public let title: String
    public let videoURL: URL?
    public let posterURL: URL?
    public let durationSeconds: Int?
    public let description: String?
    public let nextLessonId: String?
    public let previousLessonId: String?
    public let quiz: LessonQuiz?

    public init(id: String, courseId: String, title: String, videoURL: URL?, posterURL: URL?, durationSeconds: Int?, description: String?, nextLessonId: String?, previousLessonId: String?, quiz: LessonQuiz?) {
        self.id = id
        self.courseId = courseId
        self.title = title
        self.videoURL = videoURL
        self.posterURL = posterURL
        self.durationSeconds = durationSeconds
        self.description = description
        self.nextLessonId = nextLessonId
        self.previousLessonId = previousLessonId
        self.quiz = quiz
    }
}

public struct LessonQuiz: Codable, Equatable, Sendable {
    public let enabled: Bool
    public let title: String?
    public let passingScore: Int          // default 80 in web
    public let questions: [QuizQuestion]

    public init(enabled: Bool, title: String?, passingScore: Int, questions: [QuizQuestion]) {
        self.enabled = enabled
        self.title = title
        self.passingScore = passingScore
        self.questions = questions
    }
}

public enum QuizQuestionType: String, Codable, Sendable {
    case single, multiple
}

public struct QuizQuestion: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let prompt: String
    public let questionType: QuizQuestionType
    public let options: [QuizOption]
    public let explanation: String?

    public init(id: String, prompt: String, questionType: QuizQuestionType, options: [QuizOption], explanation: String?) {
        self.id = id
        self.prompt = prompt
        self.questionType = questionType
        self.options = options
        self.explanation = explanation
    }

    // The backend omits `id` when the source question has none. Fall back to the
    // prompt so the value stays decodable and Identifiable/Equatable stay stable.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let prompt = try container.decode(String.self, forKey: .prompt)
        self.prompt = prompt
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? prompt
        self.questionType = try container.decode(QuizQuestionType.self, forKey: .questionType)
        self.options = try container.decode([QuizOption].self, forKey: .options)
        self.explanation = try container.decodeIfPresent(String.self, forKey: .explanation)
    }
}

public struct QuizOption: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let label: String
    public let isCorrect: Bool

    public init(id: String, label: String, isCorrect: Bool) {
        self.id = id
        self.label = label
        self.isCorrect = isCorrect
    }

    // The backend omits `id` when the source option has none. Fall back to the
    // label so the value stays decodable and Identifiable/Equatable stay stable.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let label = try container.decode(String.self, forKey: .label)
        self.label = label
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? label
        self.isCorrect = try container.decode(Bool.self, forKey: .isCorrect)
    }
}
