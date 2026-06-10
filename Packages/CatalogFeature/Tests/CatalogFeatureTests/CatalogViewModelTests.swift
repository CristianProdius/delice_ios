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

    @MainActor
    func testFilterBySearchText() async {
        let api = MockAPIClient()
        let vm = CatalogViewModel(service: CatalogService(api: api), locale: "en")
        await vm.loadCourses()
        XCTAssertGreaterThan(vm.courses.count, 0)

        vm.searchText = "Ganache"
        XCTAssertEqual(vm.filteredCourses.count, 1)
        XCTAssertTrue(vm.filteredCourses[0].title.localizedCaseInsensitiveContains("Ganache"))

        vm.searchText = ""
        XCTAssertEqual(vm.filteredCourses.count, vm.courses.count)
    }

    @MainActor
    func testFilterByCategory() async {
        let api = MockAPIClient()
        let vm = CatalogViewModel(service: CatalogService(api: api), locale: "en")
        await vm.loadCourses()

        vm.toggleCategory(.workshop)
        XCTAssertTrue(vm.filteredCourses.allSatisfy { $0.courseType == .workshop })

        vm.toggleCategory(.course)
        XCTAssertTrue(vm.filteredCourses.allSatisfy {
            $0.courseType == .workshop || $0.courseType == .course
        })

        vm.clearFilters()
        XCTAssertEqual(vm.filteredCourses.count, vm.courses.count)
        XCTAssertFalse(vm.hasActiveFilters)
    }
}
