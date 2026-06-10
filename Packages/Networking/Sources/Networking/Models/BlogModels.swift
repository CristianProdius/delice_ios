import Foundation

public struct BlogPostSummary: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let excerpt: String
    public let slug: String
    public let imageURL: URL?
    public let publishedAt: Date?
    public let readingMinutes: Int?

    public init(
        id: String,
        title: String,
        excerpt: String,
        slug: String,
        imageURL: URL?,
        publishedAt: Date?,
        readingMinutes: Int?
    ) {
        self.id = id
        self.title = title
        self.excerpt = excerpt
        self.slug = slug
        self.imageURL = imageURL
        self.publishedAt = publishedAt
        self.readingMinutes = readingMinutes
    }
}

public struct BlogPostDetail: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let excerpt: String
    public let slug: String
    public let imageURL: URL?
    public let publishedAt: Date?
    public let readingMinutes: Int?
    public let authorName: String?
    public let authorAvatarURL: URL?
    /// Body is plain text split into paragraphs (separated by \n\n). Renders as a stack of Text.
    public let bodyParagraphs: [String]

    public init(id: String, title: String, excerpt: String, slug: String, imageURL: URL?, publishedAt: Date?, readingMinutes: Int?, authorName: String?, authorAvatarURL: URL?, bodyParagraphs: [String]) {
        self.id = id
        self.title = title
        self.excerpt = excerpt
        self.slug = slug
        self.imageURL = imageURL
        self.publishedAt = publishedAt
        self.readingMinutes = readingMinutes
        self.authorName = authorName
        self.authorAvatarURL = authorAvatarURL
        self.bodyParagraphs = bodyParagraphs
    }
}
