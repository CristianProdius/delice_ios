import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class DashboardViewModel {
    public private(set) var enrollments: [EnrolledCourse] = []
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: DashboardServicing
    private let locale: String

    public init(service: DashboardServicing, locale: String) {
        self.service = service; self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            enrollments = try await service.myCourses(locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load."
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
