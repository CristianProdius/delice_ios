import XCTest
@testable import Networking

final class NetworkingTests: XCTestCase {
    func testVersion() {
        XCTAssertEqual(Networking.version, "0.1.0")
    }
}
