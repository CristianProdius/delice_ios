import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Bundled image assets shipped inside the DesignSystem package.
public enum DeliceAssets {
    /// Full-bleed hero/background photograph (sourced from delice.academy) used on the
    /// auth/welcome surfaces. `nil` only if the resource is missing — callers should fall
    /// back to a brand color so the screen still renders.
    public static let authHero: Image? = loadImage(named: "auth-hero", ext: "jpg")

    /// Full Délice brand lockup (emblem + wordmark + "Chocolate & Berries"), caramel tint,
    /// transparent background — sourced from the delice.academy marketing site.
    public static let logoFull: Image? = loadImage(named: "delice-logo-full", ext: "png")

    private static func loadImage(named: String, ext: String) -> Image? {
        guard let url = Bundle.module.url(forResource: named, withExtension: ext),
              let data = try? Data(contentsOf: url) else { return nil }
        #if canImport(UIKit)
        guard let ui = UIImage(data: data) else { return nil }
        return Image(uiImage: ui)
        #elseif canImport(AppKit)
        guard let ns = NSImage(data: data) else { return nil }
        return Image(nsImage: ns)
        #else
        return nil
        #endif
    }
}
