import Foundation
import Networking

public protocol LessonServicing: Sendable {
    func lesson(courseId: String, lessonId: String, locale: String) async throws -> LessonDetail
    func upsertProgress(_ body: ProgressUpsert) async throws
    func progress(courseId: String) async throws -> [LessonProgress]
}

public struct LessonService: LessonServicing {
    private let api: APIClientProtocol
    public init(api: APIClientProtocol) { self.api = api }

    public func lesson(courseId: String, lessonId: String, locale: String) async throws -> LessonDetail {
        try await api.send(LessonEndpoints.lesson(courseId: courseId, lessonId: lessonId, locale: locale))
    }

    public func upsertProgress(_ body: ProgressUpsert) async throws {
        try await api.sendVoid(try LessonEndpoints.upsertProgress(body))
    }

    public func progress(courseId: String) async throws -> [LessonProgress] {
        try await api.send(LessonEndpoints.lessonProgress(courseId: courseId))
    }
}
