import Foundation

public enum TasteProfileGoal: String, Codable, Sendable, CaseIterable {
    case learn, shop, gift, practice
}

public enum TasteFlavor: String, Codable, Sendable, CaseIterable {
    case dark, milk, fruit, nuts, caramel, classic
}

public struct TasteProfileRequest: Codable, Equatable, Sendable {
    public let goal: TasteProfileGoal
    public let skillLevel: SkillLevel
    public let flavors: [TasteFlavor]
    public let allergensToAvoid: [String]?
    public let locale: String?

    public init(goal: TasteProfileGoal,
                skillLevel: SkillLevel,
                flavors: [TasteFlavor],
                allergensToAvoid: [String]? = nil,
                locale: String? = nil) {
        self.goal = goal
        self.skillLevel = skillLevel
        self.flavors = flavors
        self.allergensToAvoid = allergensToAvoid
        self.locale = locale
    }
}

public enum TasteRecommendationKind: String, Codable, Sendable {
    case course, product
}

public struct TasteRecommendation: Codable, Equatable, Identifiable, Sendable {
    public let kind: TasteRecommendationKind
    public let id: String
    public let title: String
    public let slug: String
    public let description: String?
    public let imageURL: URL?
    public let reason: String
    public let score: Int
    public let price: Double
    public let currency: String?
    public let courseType: CourseType?
    public let skillLevel: SkillLevel?
    public let availability: ProductAvailability?

    public init(kind: TasteRecommendationKind,
                id: String,
                title: String,
                slug: String,
                description: String?,
                imageURL: URL?,
                reason: String,
                score: Int,
                price: Double,
                currency: String?,
                courseType: CourseType? = nil,
                skillLevel: SkillLevel? = nil,
                availability: ProductAvailability? = nil) {
        self.kind = kind
        self.id = id
        self.title = title
        self.slug = slug
        self.description = description
        self.imageURL = imageURL
        self.reason = reason
        self.score = score
        self.price = price
        self.currency = currency
        self.courseType = courseType
        self.skillLevel = skillLevel
        self.availability = availability
    }
}

public struct TasteRecommendationsResponse: Codable, Equatable, Sendable {
    public let profile: TasteProfileRequest
    public let recommendations: [TasteRecommendation]

    public init(profile: TasteProfileRequest, recommendations: [TasteRecommendation]) {
        self.profile = profile
        self.recommendations = recommendations
    }
}

public enum AIContext: Codable, Equatable, Sendable {
    case dashboard
    case catalog
    case course(courseSlug: String)
    case lesson(courseSlug: String, lessonId: String)
    case shop
    case product(productSlug: String)
    case cart(itemSlugs: [String])

    private enum CodingKeys: String, CodingKey {
        case kind, courseSlug, lessonId, productSlug, itemSlugs
    }

    private enum Kind: String, Codable {
        case dashboard, catalog, course, lesson, shop, product, cart
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(Kind.self, forKey: .kind)
        switch kind {
        case .dashboard:
            self = .dashboard
        case .catalog:
            self = .catalog
        case .shop:
            self = .shop
        case .course:
            self = .course(courseSlug: try container.decode(String.self, forKey: .courseSlug))
        case .lesson:
            self = .lesson(
                courseSlug: try container.decode(String.self, forKey: .courseSlug),
                lessonId: try container.decode(String.self, forKey: .lessonId)
            )
        case .product:
            self = .product(productSlug: try container.decode(String.self, forKey: .productSlug))
        case .cart:
            self = .cart(itemSlugs: try container.decode([String].self, forKey: .itemSlugs))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .dashboard:
            try container.encode(Kind.dashboard, forKey: .kind)
        case .catalog:
            try container.encode(Kind.catalog, forKey: .kind)
        case .shop:
            try container.encode(Kind.shop, forKey: .kind)
        case .course(let courseSlug):
            try container.encode(Kind.course, forKey: .kind)
            try container.encode(courseSlug, forKey: .courseSlug)
        case .lesson(let courseSlug, let lessonId):
            try container.encode(Kind.lesson, forKey: .kind)
            try container.encode(courseSlug, forKey: .courseSlug)
            try container.encode(lessonId, forKey: .lessonId)
        case .product(let productSlug):
            try container.encode(Kind.product, forKey: .kind)
            try container.encode(productSlug, forKey: .productSlug)
        case .cart(let itemSlugs):
            try container.encode(Kind.cart, forKey: .kind)
            try container.encode(itemSlugs, forKey: .itemSlugs)
        }
    }
}

public struct AIPromptRequest: Codable, Equatable, Sendable {
    public let context: AIContext
    public let locale: String?

    public init(context: AIContext, locale: String? = nil) {
        self.context = context
        self.locale = locale
    }
}

public struct AIPromptSuggestion: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let prompt: String

    public init(id: String, title: String, prompt: String) {
        self.id = id
        self.title = title
        self.prompt = prompt
    }
}

public struct AIPromptResponse: Codable, Equatable, Sendable {
    public let context: AIContext
    public let suggestions: [AIPromptSuggestion]

    public init(context: AIContext, suggestions: [AIPromptSuggestion]) {
        self.context = context
        self.suggestions = suggestions
    }
}

public enum AIReplyRole: String, Codable, Sendable {
    case user, assistant
}

public struct AIReplyHistoryMessage: Codable, Equatable, Sendable {
    public let role: AIReplyRole
    public let text: String

    public init(role: AIReplyRole, text: String) {
        self.role = role
        self.text = text
    }
}

public struct AIReplyRequest: Codable, Equatable, Sendable {
    public let message: String
    public let history: [AIReplyHistoryMessage]?
    public let context: AIContext
    public let locale: String?

    public init(message: String,
                history: [AIReplyHistoryMessage]? = nil,
                context: AIContext,
                locale: String? = nil) {
        self.message = message
        self.history = history
        self.context = context
        self.locale = locale
    }
}

public enum AIReplySourceKind: String, Codable, Sendable {
    case course, lesson, product, shop, catalog
}

public struct AIReplySource: Codable, Equatable, Sendable {
    public let kind: AIReplySourceKind
    public let title: String
    public let slug: String?

    public init(kind: AIReplySourceKind, title: String, slug: String? = nil) {
        self.kind = kind
        self.title = title
        self.slug = slug
    }
}

public struct AIReplyResponse: Codable, Equatable, Sendable {
    public let context: AIContext
    public let reply: String
    public let sources: [AIReplySource]

    public init(context: AIContext, reply: String, sources: [AIReplySource]) {
        self.context = context
        self.reply = reply
        self.sources = sources
    }
}
