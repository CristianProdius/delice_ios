import Foundation

public enum ShopEndpoints {
    public static func products(locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/products", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)],
                    requiresAuth: false)
    }

    public static func product(slug: String, locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/products/\(slug)", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)],
                    requiresAuth: false)
    }
}
