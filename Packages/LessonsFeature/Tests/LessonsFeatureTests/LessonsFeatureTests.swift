import XCTest
@testable import LessonsFeature

final class LessonsFeatureTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(LessonsFeature.version, "0.1.0")
    }
}
