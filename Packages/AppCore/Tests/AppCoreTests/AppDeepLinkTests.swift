import XCTest
@testable import AppCore

final class AppDeepLinkTests: XCTestCase {
    func testParsesCustomSchemeDestinations() {
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "delice://course/bean-to-bar")!),
            .course(slug: "bean-to-bar")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "delice://product/dark-cherry-bar")!),
            .product(slug: "dark-cherry-bar")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "delice://lesson/bean-to-bar/lesson-1")!),
            .lesson(courseId: "bean-to-bar", lessonId: "lesson-1")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "delice://cart")!),
            .cart
        )
    }

    func testParsesUniversalURLs() {
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "https://delice.academy/school/bean-to-bar")!),
            .course(slug: "bean-to-bar")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "https://delice.academy/shop/dark-cherry-bar")!),
            .product(slug: "dark-cherry-bar")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "https://delice.academy/learn/bean-to-bar/lesson-1")!),
            .lesson(courseId: "bean-to-bar", lessonId: "lesson-1")
        )
        XCTAssertEqual(
            AppDeepLink(url: URL(string: "https://delice.academy/cart")!),
            .cart
        )
    }

    func testRejectsUnsupportedURLs() {
        XCTAssertNil(AppDeepLink(url: URL(string: "https://example.com/shop/dark-cherry-bar")!))
        XCTAssertNil(AppDeepLink(url: URL(string: "delice://unknown/path")!))
        XCTAssertNil(AppDeepLink(url: URL(string: "delice://lesson/course-only")!))
    }
}
