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
        // The bundled Playfair is a variable font registered under the PostScript name
        // "PlayfairDisplay-Regular" — there is NO "PlayfairDisplay-Bold" face, so asking for
        // it silently fell back to the system sans-serif. Request the real registered face and
        // apply bold weight (engages the variable weight axis) so titles render in the brand serif.
        return Font.custom("PlayfairDisplay-Regular", size: size, relativeTo: .title).weight(.bold)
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
