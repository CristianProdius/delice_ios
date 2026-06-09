import Foundation

public enum CatalogEndpoints {
    public static func courses(locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/courses", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)],
                    requiresAuth: false)
    }

    public static func course(slug: String, locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/courses/\(slug)", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)])
    }
}
