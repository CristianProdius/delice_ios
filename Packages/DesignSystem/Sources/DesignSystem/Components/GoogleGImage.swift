import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Official Google G mark for "Continue with Google" / "Sign in with Google" buttons.
/// Per Google Identity Brand Guidelines, do not recolor or distort.
public struct GoogleGImage: View {
    public let size: CGFloat

    public init(size: CGFloat = 18) {
        self.size = size
    }

    public var body: some View {
        if let url = Bundle.module.url(forResource: "google-g", withExtension: "png"),
           let data = try? Data(contentsOf: url),
           let img = loadImage(data: data) {
            img
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            // Fallback: a styled letter approximation, used only if the asset fails to load.
            Text("G")
                .font(.system(size: size, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.26, green: 0.52, blue: 0.96))
                .frame(width: size, height: size)
        }
    }

    private func loadImage(data: Data) -> Image? {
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
