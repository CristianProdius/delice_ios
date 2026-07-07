import Foundation

public enum AppDeepLink: Equatable, Hashable, Sendable {
    case course(slug: String)
    case product(slug: String)
    case lesson(courseId: String, lessonId: String)
    case cart

    public init?(url: URL) {
        if url.scheme == "delice" {
            self.init(customSchemeURL: url)
            return
        }

        if ["delice.academy", "www.delice.academy"].contains(url.host?.lowercased()) {
            self.init(pathComponents: url.pathComponents.filter { $0 != "/" })
            return
        }

        return nil
    }

    private init?(customSchemeURL url: URL) {
        let parts = [url.host].compactMap { $0 } + url.pathComponents.filter { $0 != "/" }
        self.init(pathComponents: parts)
    }

    private init?(pathComponents parts: [String]) {
        guard let first = parts.first else { return nil }

        if ["course", "courses", "school"].contains(first), parts.count == 2 {
            self = .course(slug: parts[1])
        } else if ["product", "products", "shop"].contains(first), parts.count == 2 {
            self = .product(slug: parts[1])
        } else if ["lesson", "learn"].contains(first), parts.count == 3 {
            self = .lesson(courseId: parts[1], lessonId: parts[2])
        } else if ["cart", "checkout"].contains(first), parts.count == 1 {
            self = .cart
        } else {
            return nil
        }
    }
}
