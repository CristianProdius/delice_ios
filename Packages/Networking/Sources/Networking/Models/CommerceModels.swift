import Foundation

public enum ProductAvailability: String, Codable, Sendable {
    case inStock = "in_stock"
    case lowStock = "low_stock"
    case outOfStock = "out_of_stock"
    case preorder
}

public struct ProductSummary: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let slug: String
    public let shortDescription: String?
    public let price: Double
    public let currency: String
    public let category: String?
    public let featured: Bool
    public let availability: ProductAvailability
    public let imageURL: URL?
    public let weightGrams: Int?

    public init(id: String, name: String, slug: String, shortDescription: String?, price: Double, currency: String, category: String?, featured: Bool, availability: ProductAvailability, imageURL: URL?, weightGrams: Int?) {
        self.id = id; self.name = name; self.slug = slug
        self.shortDescription = shortDescription; self.price = price
        self.currency = currency; self.category = category; self.featured = featured
        self.availability = availability; self.imageURL = imageURL; self.weightGrams = weightGrams
    }
}

public struct ProductDetail: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let slug: String
    public let description: String?
    public let shortDescription: String?
    public let price: Double
    public let currency: String
    public let category: String?
    public let featured: Bool
    public let availability: ProductAvailability
    public let imageURL: URL?
    public let galleryImageURLs: [URL]
    public let weightGrams: Int?
    public let allergens: [String]

    public init(id: String, name: String, slug: String, description: String?, shortDescription: String?, price: Double, currency: String, category: String?, featured: Bool, availability: ProductAvailability, imageURL: URL?, galleryImageURLs: [URL], weightGrams: Int?, allergens: [String]) {
        self.id = id; self.name = name; self.slug = slug
        self.description = description; self.shortDescription = shortDescription
        self.price = price; self.currency = currency; self.category = category; self.featured = featured
        self.availability = availability; self.imageURL = imageURL; self.galleryImageURLs = galleryImageURLs
        self.weightGrams = weightGrams; self.allergens = allergens
    }
}
