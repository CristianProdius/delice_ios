import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class CatalogViewModel {
    public private(set) var courses: [CourseSummary] = []
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: CatalogServicing
    private let locale: String

    public init(service: CatalogServicing, locale: String) {
        self.service = service; self.locale = locale
    }

    public var totalLessonCount: Int {
        courses.reduce(0) { $0 + $1.lessonCount }
    }

    public func loadCourses() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            courses = try await service.listCourses(locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load courses."
        }
    }
}

@MainActor
@Observable
public final class CourseDetailViewModel {
    public private(set) var course: CourseDetail?
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: CatalogServicing
    private let slug: String
    private let locale: String

    public init(service: CatalogServicing, slug: String, locale: String) {
        self.service = service; self.slug = slug; self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            course = try await service.course(slug: slug, locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load course."
        }
    }
}
