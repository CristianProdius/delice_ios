import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class DashboardViewModel {
    public private(set) var enrollments: [EnrolledCourse] = []
    public private(set) var featuredBlog: BlogPostSummary?
    public private(set) var recentBlogs: [BlogPostSummary] = []
    public private(set) var discoverCourses: [CourseSummary] = []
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

        // Run enrollments + blog + discover concurrently. Blog and discover are best-effort —
        // a failure there must not impact the dashboard's primary content.
        async let coursesTask: Void = loadCourses()
        async let blogTask: Void = loadBlog()
        async let discoverTask: Void = loadDiscover()
        _ = await (coursesTask, blogTask, discoverTask)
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
            let posts: [BlogPostSummary] = try await api.send(BlogEndpoints.list(locale: locale))
            // Prefer a `featured` post; otherwise the most recent.
            featuredBlog = posts.first(where: { $0.featured }) ?? posts.first
            // Stash a small list (excluding the featured one) for the empty-state read list.
            recentBlogs = Array(posts.filter { $0.id != featuredBlog?.id }.prefix(3))
        } catch {
            featuredBlog = nil
            recentBlogs = []
        }
    }

    /// Pulled lazily so the empty Learning tab still has something to browse.
    public func loadDiscover() async {
        do {
            let all: [CourseSummary] = try await api.send(CatalogEndpoints.courses(locale: locale))
            discoverCourses = Array(all.prefix(4))
        } catch {
            discoverCourses = []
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
