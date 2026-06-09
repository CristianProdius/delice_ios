import XCTest
import SwiftUI
@testable import DesignSystem

#if canImport(UIKit)
import UIKit
#endif

final class TypographyTests: XCTestCase {
    #if canImport(UIKit)
    func testFontsRegisterAtModuleLoad() {
        DeliceFonts.registerOnce()
        let names = UIFont.familyNames
        XCTAssertTrue(names.contains(where: { $0.contains("Playfair") }),
                      "Playfair Display should register")
        XCTAssertTrue(names.contains(where: { $0.contains("Inter") }),
                      "Inter should register")
    }
    #endif

    func testTypographyHelpersDontCrash() {
        // Smoke test — these should not crash even on macOS (where registration may be skipped).
        _ = DeliceTypography.display(size: 32)
        _ = DeliceTypography.displayBold(size: 24)
        _ = DeliceTypography.body()
        _ = DeliceTypography.bodyMedium()
        _ = DeliceTypography.bodySemibold()
    }
}
