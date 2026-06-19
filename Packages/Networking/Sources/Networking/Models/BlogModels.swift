import Foundation

public enum BlogCategory: String, Codable, Sendable, CaseIterable {
    case recipes, techniques, events, news, tips
}

public struct BlogPostSummary: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let slug: String
    public let excerpt: String?
    public let author: String
    public let category: BlogCategory?
    public let tags: [String]
    public let featured: Bool
    public let coverImageURL: URL?
    public let publishedAt: Date
    public let updatedAt: Date

    public init(
        id: String,
        title: String,
        slug: String,
        excerpt: String?,
        author: String,
        category: BlogCategory?,
        tags: [String],
        featured: Bool,
        coverImageURL: URL?,
        publishedAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.title = title
        self.slug = slug
        self.excerpt = excerpt
        self.author = author
        self.category = category
        self.tags = tags
        self.featured = featured
        self.coverImageURL = coverImageURL
        self.publishedAt = publishedAt
        self.updatedAt = updatedAt
    }

    /// Rough reading-time estimate based on excerpt length. Real value is on detail
    /// (`BlogPostDetail.readingMinutes`) using the full content.
    public var estimatedReadingMinutes: Int? {
        guard let excerpt, !excerpt.isEmpty else { return nil }
        let words = excerpt.split(whereSeparator: { $0.isWhitespace }).count
        return max(2, Int(ceil(Double(words) / 200.0)))
    }
}

public struct BlogPostDetail: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let slug: String
    public let excerpt: String?
    public let author: String
    public let category: BlogCategory?
    public let tags: [String]
    public let featured: Bool
    public let coverImageURL: URL?
    public let publishedAt: Date
    public let updatedAt: Date
    /// Plain text body (rich text already flattened server-side).
    public let content: String

    public init(
        id: String,
        title: String,
        slug: String,
        excerpt: String?,
        author: String,
        category: BlogCategory?,
        tags: [String],
        featured: Bool,
        coverImageURL: URL?,
        publishedAt: Date,
        updatedAt: Date,
        content: String
    ) {
        self.id = id
        self.title = title
        self.slug = slug
        self.excerpt = excerpt
        self.author = author
        self.category = category
        self.tags = tags
        self.featured = featured
        self.coverImageURL = coverImageURL
        self.publishedAt = publishedAt
        self.updatedAt = updatedAt
        self.content = content
    }

    /// Splits `content` into paragraphs on blank lines for vertical-stack rendering.
    public var paragraphs: [String] {
        content
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    public var readingMinutes: Int {
        let words = content.split(whereSeparator: { $0.isWhitespace }).count
        return max(1, Int(ceil(Double(words) / 200.0)))
    }
}
