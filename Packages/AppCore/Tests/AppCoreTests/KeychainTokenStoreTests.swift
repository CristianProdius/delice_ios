import XCTest
@testable import AppCore
import Networking

final class KeychainTokenStoreTests: XCTestCase {
    func testRoundTrip() async {
        let service = "test.delice.\(UUID().uuidString)"
        let store = KeychainTokenStore(service: service)
        await store.clear()

        await store.saveTokens(access: "A", refresh: "R", expiresAt: nil)

        let access = await store.accessToken()
        let refresh = await store.refreshToken()
        XCTAssertEqual(access, "A")
        XCTAssertEqual(refresh, "R")

        await store.clear()
        let afterClear = await store.accessToken()
        XCTAssertNil(afterClear)
    }
}
