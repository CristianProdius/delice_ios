import Foundation
import Networking

public protocol ShopServicing: Sendable {
    func listProducts(locale: String) async throws -> [ProductSummary]
    func product(slug: String, locale: String) async throws -> ProductDetail
}

public struct ShopService: ShopServicing {
    private let api: APIClientProtocol
    public init(api: APIClientProtocol) { self.api = api }

    public func listProducts(locale: String) async throws -> [ProductSummary] {
        try await api.send(ShopEndpoints.products(locale: locale))
    }

    public func product(slug: String, locale: String) async throws -> ProductDetail {
        try await api.send(ShopEndpoints.product(slug: slug, locale: locale))
    }
}
