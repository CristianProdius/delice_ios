import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class DashboardViewModel {
    public private(set) var enrollments: [EnrolledCourse] = []
    public private(set) var featuredBlog: BlogPostSummary?
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: DashboardServicing
    private let api: APIClientProtocol
    private let locale: String

    public init(service: DashboardServicing, api: APIClientProtocol, locale: String) {
        self.service = service
        self.api = api
        self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }

        // Run enrollments + featured blog concurrently. The blog is best-effort —
        // a failure there must not impact the dashboard's primary content.
        async let coursesTask: Void = loadCourses()
        async let blogTask: Void = loadBlog()
        _ = await (coursesTask, blogTask)
    }

    private func loadCourses() async {
        do {
            enrollments = try await service.myCourses(locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load."
        }
    }

    public func loadBlog() async {
        do {
            let endpoint = BlogEndpoints.latest(locale: locale, limit: 1)
            let posts: [BlogPostSummary] = try await api.send(endpoint)
            featuredBlog = posts.first
        } catch {
            // Silent — featured blog is optional.
            featuredBlog = nil
        }
    }

    public var continueCourse: EnrolledCourse? {
        enrollments
            .filter { $0.progressPercent > 0 && $0.progressPercent < 100 }
            .sorted { $0.progressPercent > $1.progressPercent }
            .first
        ?? enrollments.first(where: { $0.progressPercent == 0 })
    }

    public var enrolledCount: Int { enrollments.count }

    public var completedLessons: Int {
        enrollments.reduce(0) { $0 + $1.completedLessons }
    }

    public var totalLessons: Int {
        enrollments.reduce(0) { $0 + $1.totalLessons }
    }

    public var overallPercent: Double {
        let total = totalLessons
        let done  = completedLessons
        guard total > 0 else { return 0 }
        return (Double(done) / Double(total)) * 100
    }
}
