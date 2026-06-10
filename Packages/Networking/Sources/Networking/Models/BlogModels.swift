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
