import Foundation

public struct LessonProgress: Codable, Equatable, Sendable {
    public let lessonId: String
    public let enrollmentId: String?
    public let completed: Bool
    public let progressPercent: Double
    public let lastPositionSeconds: Int
    public let updatedAt: Date?

    public init(lessonId: String, enrollmentId: String?, completed: Bool, progressPercent: Double, lastPositionSeconds: Int, updatedAt: Date?) {
        self.lessonId = lessonId
        self.enrollmentId = enrollmentId
        self.completed = completed
        self.progressPercent = progressPercent
        self.lastPositionSeconds = lastPositionSeconds
        self.updatedAt = updatedAt
    }
}

public struct ProgressUpsert: Codable, Sendable {
    public let cmsCourseId: String
    public let cmsLessonId: String
    public let completed: Bool?
    public let lastPositionSeconds: Int?
    public let progressPercent: Double?

    public init(cmsCourseId: String, cmsLessonId: String, completed: Bool? = nil, lastPositionSeconds: Int? = nil, progressPercent: Double? = nil) {
        self.cmsCourseId = cmsCourseId
        self.cmsLessonId = cmsLessonId
        self.completed = completed
        self.lastPositionSeconds = lastPositionSeconds
        self.progressPercent = progressPercent
    }
}

public struct EnrolledCourse: Codable, Equatable, Identifiable, Sendable {
    public let enrollmentId: String
    public let course: CourseSummary
    public let progressPercent: Double
    public let completedLessons: Int
    public let totalLessons: Int
    public let nextLessonId: String?

    public var id: String { enrollmentId }

    public init(enrollmentId: String, course: CourseSummary, progressPercent: Double, completedLessons: Int, totalLessons: Int, nextLessonId: String?) {
        self.enrollmentId = enrollmentId
        self.course = course
        self.progressPercent = progressPercent
        self.completedLessons = completedLessons
        self.totalLessons = totalLessons
        self.nextLessonId = nextLessonId
    }
}
