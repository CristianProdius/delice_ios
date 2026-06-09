import XCTest
@testable import AuthFeature

final class AuthFeatureTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(AuthFeature.version, "0.1.0")
    }
}
