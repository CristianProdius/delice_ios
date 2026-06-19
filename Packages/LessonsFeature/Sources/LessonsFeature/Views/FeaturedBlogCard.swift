import SwiftUI
import DesignSystem
import Networking

struct FeaturedBlogCard: View {
    let post: BlogPostSummary
    let width: CGFloat?
    var onTap: () -> Void

    init(post: BlogPostSummary, width: CGFloat? = nil, onTap: @escaping () -> Void) {
        self.post = post
        self.width = width
        self.onTap = onTap
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: DeliceSpacing.md) {
                thumbnail
                content
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .padding(.trailing, 2)
                    .accessibilityHidden(true)
            }
            .padding(DeliceSpacing.sm + 2)
            .background(DeliceColors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DeliceRadius.lg)
                    .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
            .frame(width: width)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text(String(localized: "blog.openHint", defaultValue: "Open the article")))
    }

    private var thumbnail: some View {
        AsyncImage(url: post.coverImageURL) { phase in
            Group {
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                case .empty, .failure:
                    LinearGradient(
                        colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                @unknown default: DeliceColors.brandPrimary
                }
            }
        }
        .frame(width: 64, height: 64)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "doc.richtext.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(DeliceColors.brandAccent)
                    .accessibilityHidden(true)
                Text(String(localized: "blog.eyebrow", defaultValue: "FROM THE BLOG"))
                    .font(DeliceTypography.bodySemibold(size: 9))
                    .tracking(1.5)
                    .foregroundStyle(DeliceColors.brandAccent)
                if let mins = post.estimatedReadingMinutes {
                    Text("·")
                        .font(DeliceTypography.body(size: 9))
                        .foregroundStyle(DeliceColors.mutedFG)
                    Text("^[\(mins) min](inflect: true)")
                        .font(DeliceTypography.body(size: 9))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .tracking(0.5)
                }
            }

            Text(post.title)
                .font(DeliceTypography.displayBold(size: 15))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
