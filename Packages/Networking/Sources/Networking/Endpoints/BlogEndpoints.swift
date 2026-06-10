import Foundation

public enum BlogEndpoints {
    public static func latest(locale: String, limit: Int = 1) -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/blog/latest",
            method: .get,
            query: [
                URLQueryItem(name: "locale", value: locale),
                URLQueryItem(name: "limit", value: String(limit))
            ],
            requiresAuth: false
        )
    }

    public static func detail(slug: String, locale: String) -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/blog/\(slug)",
            method: .get,
            query: [URLQueryItem(name: "locale", value: locale)],
            requiresAuth: false
        )
    }
}
