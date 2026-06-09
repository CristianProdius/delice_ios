import Foundation

public enum DashboardEndpoints {
    public static func myCourses(locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/dashboard/courses", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)])
    }
}
