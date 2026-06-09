import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public struct DeliceLogo: View {
    public let height: CGFloat

    public init(height: CGFloat = 64) {
        self.height = height
    }

    public var body: some View {
        if let url = Bundle.module.url(forResource: "logo", withExtension: "png"),
           let data = try? Data(contentsOf: url),
           let img = loadImage(data: data) {
            img
                .resizable()
                .scaledToFit()
                .frame(height: height)
        } else {
            fallback
        }
    }

    private func loadImage(data: Data) -> Image? {
        #if canImport(UIKit)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif canImport(AppKit)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #else
        return nil
        #endif
    }

    @ViewBuilder
    private var fallback: some View {
        VStack(spacing: 2) {
            Text("DÉLICE")
                .font(DeliceTypography.display(size: height * 0.45))
                .foregroundStyle(DeliceColors.brandPrimary)
                .tracking(height * 0.05)
            Text("Chocolate & Berries")
                .font(DeliceTypography.body(size: height * 0.18))
                .italic()
                .foregroundStyle(DeliceColors.brandAccent)
        }
        .frame(height: height)
    }
}

#Preview {
    VStack(spacing: 20) {
        DeliceLogo(height: 64)
        DeliceLogo(height: 100)
        DeliceLogo(height: 140)
    }
}
