import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Avatar slot used in headers.
/// Priority: remote image (if `imageURL` is set) → initials (if `initials` is non-empty) → person icon.
/// The visual is always a circle with a brand-accent border.
public struct DefaultAvatar: View {
    public let size: CGFloat
    public let imageURL: URL?
    public let initials: String?

    public init(size: CGFloat = 36, imageURL: URL? = nil, initials: String? = nil) {
        self.size = size
        self.imageURL = imageURL
        self.initials = initials
    }

    public var body: some View {
        Group {
            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                    case .empty, .failure:
                        initialsOrIcon
                    @unknown default:
                        initialsOrIcon
                    }
                }
            } else {
                initialsOrIcon
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.45), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var initialsOrIcon: some View {
        if let trimmed = initials?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty {
            ZStack {
                LinearGradient(
                    colors: [DeliceColors.brandPrimary, DeliceColors.brandAccent],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                Text(String(trimmed.prefix(2)))
                    .font(.system(size: size * 0.42, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .accessibilityHidden(true)
            }
        } else {
            ZStack {
                Circle().fill(DeliceColors.brandAccent.opacity(0.25))
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.45, weight: .medium))
                    .foregroundStyle(DeliceColors.brandPrimaryText.opacity(0.85))
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        DefaultAvatar(size: 28, initials: "MI")
        DefaultAvatar(size: 36, initials: "C")
        DefaultAvatar(size: 48, initials: nil)
        DefaultAvatar(size: 64, initials: "AB")
    }
    .padding()
}
