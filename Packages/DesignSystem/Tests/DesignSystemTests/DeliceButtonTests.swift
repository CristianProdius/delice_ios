import XCTest
import SwiftUI
@testable import DesignSystem

final class DeliceButtonTests: XCTestCase {
    func testStyleAccessorsExist() {
        _ = DeliceButtonStyle.primary
        _ = DeliceButtonStyle.secondary
        _ = DeliceButtonStyle.ghost
        _ = DeliceButtonStyle.destructive
    }

    func testVariantInitializerWorks() {
        let style = DeliceButtonStyle(variant: .primary)
        XCTAssertEqual(style.variant, .primary)
    }
}
