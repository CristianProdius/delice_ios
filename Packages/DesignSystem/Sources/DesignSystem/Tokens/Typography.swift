import SwiftUI
import CoreText

#if canImport(UIKit)
import UIKit
#endif

public enum DeliceFonts {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var registered = false

    public static func registerOnce() {
        lock.lock(); defer { lock.unlock() }
        guard !registered else { return }
        let resources: [(name: String, ext: String)] = [
            ("PlayfairDisplay-Variable", "ttf"),
            ("Inter-Regular", "otf"),
            ("Inter-Medium", "otf"),
            ("Inter-SemiBold", "otf")
        ]
        for resource in resources {
            guard
                let url = Bundle.module.url(forResource: resource.name, withExtension: resource.ext, subdirectory: "Fonts"),
                let provider = CGDataProvider(url: url as CFURL),
                let font = CGFont(provider)
            else { continue }
            CTFontManagerRegisterGraphicsFont(font, nil)
        }
        registered = true
    }
}

public enum DeliceTypography {
    public static func display(size: CGFloat) -> Font {
        DeliceFonts.registerOnce()
        return Font.custom("PlayfairDisplay-Regular", size: size, relativeTo: .title)
    }

    public static func displayBold(size: CGFloat) -> Font {
        DeliceFonts.registerOnce()
        return Font.custom("PlayfairDisplay-Bold", size: size, relativeTo: .title)
    }

    public static func body(size: CGFloat = 16) -> Font {
        DeliceFonts.registerOnce()
        return Font.custom("Inter-Regular", size: size, relativeTo: .body)
    }

    public static func bodyMedium(size: CGFloat = 16) -> Font {
        DeliceFonts.registerOnce()
        return Font.custom("Inter-Medium", size: size, relativeTo: .body)
    }

    public static func bodySemibold(size: CGFloat = 16) -> Font {
        DeliceFonts.registerOnce()
        return Font.custom("Inter-SemiBold", size: size, relativeTo: .body)
    }
}
