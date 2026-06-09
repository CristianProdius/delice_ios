import XCTest
@testable import CatalogFeature
import Networking

final class CatalogViewModelTests: XCTestCase {
    @MainActor
    func testLoadCoursesPopulatesList() async {
        let api = MockAPIClient()
        let vm = CatalogViewModel(service: CatalogService(api: api), locale: "en")
        await vm.loadCourses()
        XCTAssertGreaterThan(vm.courses.count, 0)
        XCTAssertNil(vm.errorMessage)
    }

    @MainActor
    func testLoadCoursesSetsError() async {
        let api = MockAPIClient()
        api.failNextRequest = .transport("offline")
        let vm = CatalogViewModel(service: CatalogService(api: api), locale: "en")
        await vm.loadCourses()
        XCTAssertEqual(vm.courses.count, 0)
        XCTAssertNotNil(vm.errorMessage)
    }
}
