import XCTest
@testable import CatalogFeature

final class CatalogFeatureTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(CatalogFeature.version, "0.1.0")
    }
}
