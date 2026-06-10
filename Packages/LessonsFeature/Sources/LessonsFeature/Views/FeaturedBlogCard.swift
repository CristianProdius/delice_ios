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
            ZStack(alignment: .bottomLeading) {
                backdrop
                gradientOverlay
                eyebrow
                bottomContent
            }
            .frame(width: width, height: 210)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    private var backdrop: some View {
        AsyncImage(url: post.imageURL) { phase in
            Group {
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                case .empty, .failure:
                    LinearGradient(
                        colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                @unknown default:
                    DeliceColors.brandPrimary
                }
            }
        }
        .frame(width: width, height: 210)
        .clipped()
    }

    private var gradientOverlay: some View {
        LinearGradient(
            stops: [
                .init(color: Color.black.opacity(0.85), location: 0.0),
                .init(color: Color.black.opacity(0.55), location: 0.40),
                .init(color: Color.black.opacity(0.10), location: 0.80),
                .init(color: Color.clear,               location: 1.0)
            ],
            startPoint: .bottom, endPoint: .top
        )
        .frame(width: width, height: 210)
    }

    private var eyebrow: some View {
        VStack {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "doc.richtext.fill")
                        .font(.system(size: 10))
                        .accessibilityHidden(true)
                    Text(String(localized: "blog.eyebrow", defaultValue: "FROM THE BLOG"))
                        .font(DeliceTypography.bodySemibold(size: 10))
                        .tracking(1.5)
                }
                .foregroundStyle(DeliceColors.brandPrimary)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Capsule().fill(.white.opacity(0.95)))
                Spacer()
            }
            Spacer()
        }
        .padding(DeliceSpacing.md)
    }

    private var bottomContent: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            Text(post.title)
                .font(DeliceTypography.displayBold(size: 20))
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(post.excerpt)
                .font(DeliceTypography.body(size: 12))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            HStack {
                if let mins = post.readingMinutes {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                            .accessibilityHidden(true)
                        Text("^[\(mins) min](inflect: true) read")
                    }
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(.white.opacity(0.75))
                }
                Spacer()
                HStack(spacing: 4) {
                    Text(String(localized: "blog.readMore", defaultValue: "Read more"))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                        .accessibilityHidden(true)
                }
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(DeliceColors.brandPrimary)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(
                    Capsule().fill(
                        LinearGradient(
                            colors: [DeliceColors.amberGradientStart, DeliceColors.amberGradientEnd],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                )
            }
        }
        .padding(DeliceSpacing.lg)
        .frame(width: width, alignment: .leading)
    }
}
