import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class ShopViewModel {
    public private(set) var products: [ProductSummary] = []
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: ShopServicing
    private let locale: String

    public init(service: ShopServicing, locale: String) {
        self.service = service; self.locale = locale
    }

    public func loadProducts() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            products = try await service.listProducts(locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load products."
        }
    }

    public var featuredProduct: ProductSummary? {
        products.first(where: \.featured) ?? products.first
    }
}

@MainActor
@Observable
public final class ProductDetailViewModel {
    public private(set) var product: ProductDetail?
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let service: ShopServicing
    private let slug: String
    private let locale: String

    public init(service: ShopServicing, slug: String, locale: String) {
        self.service = service; self.slug = slug; self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            product = try await service.product(slug: slug, locale: locale)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load product."
        }
    }
}
