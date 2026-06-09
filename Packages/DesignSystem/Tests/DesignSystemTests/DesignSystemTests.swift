import XCTest
@testable import DesignSystem

final class DesignSystemTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(DesignSystem.version, "0.1.0")
    }
}
