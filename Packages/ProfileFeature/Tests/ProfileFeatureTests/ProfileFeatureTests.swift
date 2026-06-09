import XCTest
@testable import ProfileFeature

final class ProfileFeatureTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(ProfileFeature.version, "0.1.0")
    }
}
