import Foundation
import Networking

public protocol DashboardServicing: Sendable {
    func myCourses(locale: String) async throws -> [EnrolledCourse]
}

public struct DashboardService: DashboardServicing {
    private let api: APIClientProtocol
    public init(api: APIClientProtocol) { self.api = api }

    public func myCourses(locale: String) async throws -> [EnrolledCourse] {
        try await api.send(DashboardEndpoints.myCourses(locale: locale))
    }
}
