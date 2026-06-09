import XCTest
@testable import ShopFeature
import Networking

final class ShopViewModelTests: XCTestCase {
    @MainActor
    func testLoadProductsPopulatesList() async {
        let api = MockAPIClient()
        let vm = ShopViewModel(service: ShopService(api: api), locale: "en")
        await vm.loadProducts()
        XCTAssertGreaterThan(vm.products.count, 0)
        XCTAssertNil(vm.errorMessage)
    }

    @MainActor
    func testLoadProductsHandlesError() async {
        let api = MockAPIClient()
        api.failNextRequest = .transport("offline")
        let vm = ShopViewModel(service: ShopService(api: api), locale: "en")
        await vm.loadProducts()
        XCTAssertEqual(vm.products.count, 0)
        XCTAssertNotNil(vm.errorMessage)
    }
}
