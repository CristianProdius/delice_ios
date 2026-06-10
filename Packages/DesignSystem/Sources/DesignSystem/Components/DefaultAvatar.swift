import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Default user-avatar placeholder image (240x240 portrait photo from Unsplash, bundled).
/// Renders inside a circular crop. Use as the avatar slot in headers until the user
/// has a real profile image URL on `session.user.image`.
public struct DefaultAvatar: View {
    public let size: CGFloat

    public init(size: CGFloat = 36) {
        self.size = size
    }

    public var body: some View {
        if let image = Self.cachedImage {
            image
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(
                    Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.45), lineWidth: 1)
                )
        } else {
            fallback
        }
    }

    private static let cachedImage: Image? = {
        guard let url = Bundle.module.url(forResource: "default-avatar", withExtension: "jpg"),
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
    }()

    @ViewBuilder
    private var fallback: some View {
        ZStack {
            Circle().fill(DeliceColors.brandAccent.opacity(0.25))
            Image(systemName: "person.fill")
                .font(.system(size: size * 0.45, weight: .medium))
                .foregroundStyle(DeliceColors.brandPrimaryText.opacity(0.85))
        }
        .frame(width: size, height: size)
        .overlay(
            Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.45), lineWidth: 1)
        )
    }
}

#Preview {
    HStack(spacing: 16) {
        DefaultAvatar(size: 28)
        DefaultAvatar(size: 36)
        DefaultAvatar(size: 48)
        DefaultAvatar(size: 64)
    }
    .padding()
}
