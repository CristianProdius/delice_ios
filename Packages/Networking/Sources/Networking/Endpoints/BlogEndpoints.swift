import Foundation

public enum BlogEndpoints {
    /// `GET /api/mobile/posts?locale={locale}` — up to 50 most recent posts, sorted by createdAt desc.
    public static func list(locale: String) -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/posts",
            method: .get,
            query: [URLQueryItem(name: "locale", value: locale)],
            requiresAuth: false
        )
    }

    /// `GET /api/mobile/posts/{slug}?locale={locale}`
    public static func detail(slug: String, locale: String) -> APIEndpoint {
        APIEndpoint(
            path: "/api/mobile/posts/\(slug)",
            method: .get,
            query: [URLQueryItem(name: "locale", value: locale)],
            requiresAuth: false
        )
    }
}
