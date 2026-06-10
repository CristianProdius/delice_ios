import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class CatalogViewModel {
    public private(set) var courses: [CourseSummary] = []
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    public var searchText: String = ""
    public var selectedCategories: Set<CourseType> = []
    public var selectedSkillLevels: Set<SkillLevel> = []

    private let service: CatalogServicing
    private let locale: String

    public init(service: CatalogServicing, locale: String) {
        self.service = service; self.locale = locale
    }

    public var totalLessonCount: Int {
        courses.reduce(0) { $0 + $1.lessonCount }
    }

    public var filteredCourses: [CourseSummary] {
        courses.filter { course in
            let matchesSearch = searchText.isEmpty
                || course.title.localizedCaseInsensitiveContains(searchText)
                || (course.shortDescription ?? "").localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategories.isEmpty || selectedCategories.contains(course.courseType)
            let matchesSkill = selectedSkillLevels.isEmpty || selectedSkillLevels.contains(course.skillLevel)
            return matchesSearch && matchesCategory && matchesSkill
        }
    }

    public var hasActiveFilters: Bool {
        !searchText.isEmpty || !selectedCategories.isEmpty || !selectedSkillLevels.isEmpty
    }

    public func clearFilters() {
        searchText = ""
        selectedCategories = []
        selectedSkillLevels = []
    }

    public func toggleCategory(_ type: CourseType) {
        if selectedCategories.contains(type) { selectedCategories.remove(type) }
        else { selectedCategories.insert(type) }
    }

    public func toggleSkillLevel(_ level: SkillLevel) {
        if selectedSkillLevels.contains(level) { selectedSkillLevels.remove(level) }
        else { selectedSkillLevels.insert(level) }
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
