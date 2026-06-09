import Foundation

public enum LessonEndpoints {
    public static func lesson(courseId: String, lessonId: String, locale: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/courses/\(courseId)/lessons/\(lessonId)", method: .get,
                    query: [URLQueryItem(name: "locale", value: locale)])
    }

    public static func upsertProgress(_ body: ProgressUpsert) throws -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/lesson-progress", method: .post,
                    body: try JSONEncoder().encode(body))
    }

    public static func lessonProgress(courseId: String) -> APIEndpoint {
        APIEndpoint(path: "/api/mobile/lesson-progress", method: .get,
                    query: [URLQueryItem(name: "cmsCourseId", value: courseId)])
    }
}
