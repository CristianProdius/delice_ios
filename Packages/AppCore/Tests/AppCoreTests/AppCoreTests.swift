import XCTest
@testable import AppCore

final class AppCoreTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(AppCore.version, "0.1.0")
    }
}
