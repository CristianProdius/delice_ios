import XCTest
import SwiftUI
@testable import DesignSystem

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

final class ColorsTests: XCTestCase {
    func testBrandPrimaryIsOpaque() {
        let color = DeliceColors.brandPrimary
        #if canImport(UIKit)
        let platformColor = UIColor(color)
        var alpha: CGFloat = 0
        platformColor.getRed(nil, green: nil, blue: nil, alpha: &alpha)
        XCTAssertGreaterThan(alpha, 0.99)
        #else
        let platformColor = NSColor(color)
        let colorSpace = NSColorSpace.sRGB
        let converted = platformColor.usingColorSpace(colorSpace) ?? platformColor
        var alpha: CGFloat = 0
        converted.getRed(nil, green: nil, blue: nil, alpha: &alpha)
        XCTAssertGreaterThan(alpha, 0.99)
        #endif
    }

    func testBrandAccentIsWarmGold() {
        let color = DeliceColors.brandAccent
        #if canImport(UIKit)
        let platformColor = UIColor(color)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        platformColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertGreaterThan(red, 0.7, "accent should be warm/red-dominant")
        XCTAssertLessThan(blue, 0.6, "accent should be low-blue")
        #else
        let platformColor = NSColor(color)
        let colorSpace = NSColorSpace.sRGB
        let converted = platformColor.usingColorSpace(colorSpace) ?? platformColor
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        converted.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertGreaterThan(red, 0.7, "accent should be warm/red-dominant")
        XCTAssertLessThan(blue, 0.6, "accent should be low-blue")
        #endif
    }
}
