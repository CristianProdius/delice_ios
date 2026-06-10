import Foundation

public enum CourseType: String, Codable, Sendable, CaseIterable {
    case course, masterclass, event, workshop
}

public enum SkillLevel: String, Codable, Sendable, CaseIterable {
    case beginner, intermediate, advanced
}

public struct CourseSummary: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let slug: String
    public let shortDescription: String?
    public let price: Double
    public let courseType: CourseType
    public let skillLevel: SkillLevel
    public let imageURL: URL?
    public let chapterCount: Int
    public let lessonCount: Int
    public let duration: String?

    public init(id: String, title: String, slug: String, shortDescription: String?, price: Double, courseType: CourseType, skillLevel: SkillLevel, imageURL: URL?, chapterCount: Int, lessonCount: Int, duration: String?) {
        self.id = id
        self.title = title
        self.slug = slug
        self.shortDescription = shortDescription
        self.price = price
        self.courseType = courseType
        self.skillLevel = skillLevel
        self.imageURL = imageURL
        self.chapterCount = chapterCount
        self.lessonCount = lessonCount
        self.duration = duration
    }
}

public struct CourseDetail: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let slug: String
    public let description: String?
    public let shortDescription: String?
    public let price: Double
    public let courseType: CourseType
    public let skillLevel: SkillLevel
    public let imageURL: URL?
    public let galleryImageURLs: [URL]
    public let whatYouWillLearn: [String]
    public let chapters: [Chapter]
    public let isEnrolled: Bool
    public let duration: String?

    public init(id: String, title: String, slug: String, description: String?, shortDescription: String?, price: Double, courseType: CourseType, skillLevel: SkillLevel, imageURL: URL?, galleryImageURLs: [URL], whatYouWillLearn: [String], chapters: [Chapter], isEnrolled: Bool, duration: String?) {
        self.id = id
        self.title = title
        self.slug = slug
        self.description = description
        self.shortDescription = shortDescription
        self.price = price
        self.courseType = courseType
        self.skillLevel = skillLevel
        self.imageURL = imageURL
        self.galleryImageURLs = galleryImageURLs
        self.whatYouWillLearn = whatYouWillLearn
        self.chapters = chapters
        self.isEnrolled = isEnrolled
        self.duration = duration
    }
}

public struct Chapter: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let position: Int
    public let lessons: [LessonSummary]

    public init(id: String, title: String, position: Int, lessons: [LessonSummary]) {
        self.id = id
        self.title = title
        self.position = position
        self.lessons = lessons
    }
}

public struct LessonSummary: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let position: Int
    public let duration: String?
    public let isPreview: Bool

    public init(id: String, title: String, position: Int, duration: String?, isPreview: Bool) {
        self.id = id
        self.title = title
        self.position = position
        self.duration = duration
        self.isPreview = isPreview
    }
}
