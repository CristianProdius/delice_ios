import Foundation
import Networking

public protocol CatalogServicing: Sendable {
    func listCourses(locale: String) async throws -> [CourseSummary]
    func course(slug: String, locale: String) async throws -> CourseDetail
}

public struct CatalogService: CatalogServicing {
    private let api: APIClientProtocol
    public init(api: APIClientProtocol) { self.api = api }

    public func listCourses(locale: String) async throws -> [CourseSummary] {
        try await api.send(CatalogEndpoints.courses(locale: locale))
    }

    public func course(slug: String, locale: String) async throws -> CourseDetail {
        try await api.send(CatalogEndpoints.course(slug: slug, locale: locale))
    }
}
