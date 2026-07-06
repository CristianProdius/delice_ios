import Foundation
import Observation
import Networking
import DesignSystem

@MainActor
@Observable
public final class LessonViewModel {
    public private(set) var lesson: LessonDetail?
    public private(set) var isLoading: Bool = false
    public private(set) var notEnrolled: Bool = false
    public var errorMessage: String?

    private let service: LessonServicing
    private let progressOutbox: ProgressOutbox
    private let courseId: String
    private let lessonId: String
    private let locale: String

    public init(service: LessonServicing, progressOutbox: ProgressOutbox, courseId: String, lessonId: String, locale: String) {
        self.service = service
        self.progressOutbox = progressOutbox
        self.courseId = courseId
        self.lessonId = lessonId
        self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil; notEnrolled = false
        defer { isLoading = false }
        do {
            lesson = try await service.lesson(courseId: courseId, lessonId: lessonId, locale: locale)
        } catch APIError.forbidden(let code, _) where code == "not_enrolled" {
            notEnrolled = true
            errorMessage = appString(localized: "lesson.notEnrolled",
                                  defaultValue: "This lesson is only available to enrolled students.")
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load lesson."
        }
    }

    public func reportProgress(seconds: Int, percent: Double, completed: Bool) async {
        progressOutbox.enqueue(
            ProgressUpsert(
                cmsCourseId: courseId,
                cmsLessonId: lessonId,
                completed: completed ? true : nil,
                lastPositionSeconds: seconds,
                progressPercent: percent
            )
        )
    }
}
