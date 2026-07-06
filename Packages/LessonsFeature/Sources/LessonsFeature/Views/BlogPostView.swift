import SwiftUI
import DesignSystem
import Networking
import AppCore

@MainActor
@Observable
public final class BlogPostViewModel {
    public private(set) var post: BlogPostDetail?
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let api: APIClientProtocol
    private let slug: String
    private let locale: String

    public init(api: APIClientProtocol, slug: String, locale: String) {
        self.api = api
        self.slug = slug
        self.locale = locale
    }

    public func load() async {
        isLoading = true; errorMessage = nil
        defer { isLoading = false }
        do {
            post = try await api.send(BlogEndpoints.detail(slug: slug, locale: locale))
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load article."
        }
    }
}

public struct BlogPostView: View {
    @Bindable var viewModel: BlogPostViewModel

    public init(viewModel: BlogPostViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ScrollView {
                if let post = viewModel.post {
                    VStack(spacing: 0) {
                        heroImage(url: post.coverImageURL, width: width)

                        VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                            metaRow(post: post)

                            Text(post.title)
                                .font(DeliceTypography.displayBold(size: 28))
                                .foregroundStyle(DeliceColors.brandPrimaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            if let excerpt = post.excerpt, !excerpt.isEmpty {
                                Text(excerpt)
                                    .font(DeliceTypography.body(size: 16))
                                    .italic()
                                    .foregroundStyle(DeliceColors.secondaryFG)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            Rectangle()
                                .fill(DeliceColors.brandAccent)
                                .frame(width: 32, height: 2)

                            ForEach(Array(post.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                Text(paragraph)
                                    .font(DeliceTypography.body(size: 16))
                                    .foregroundStyle(DeliceColors.foreground)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(DeliceSpacing.lg)
                        .frame(width: width, alignment: .leading)
                    }
                    .frame(width: width)
                } else if viewModel.isLoading {
                    ProgressView()
                        .frame(width: width)
                        .padding(.top, DeliceSpacing.xxl)
                } else if let err = viewModel.errorMessage {
                    Text(err)
                        .foregroundStyle(DeliceColors.destructive)
                        .frame(width: width)
                        .padding(.top, DeliceSpacing.xxl)
                }
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbarBackground(.hidden, for: .navigationBar)
            #endif
            .task { await viewModel.load() }
        }
    }

    private func heroImage(url: URL?, width: CGFloat) -> some View {
        AsyncImage(url: url) { phase in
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
        .frame(width: width, height: 240)
        .clipped()
    }

    private func metaRow(post: BlogPostDetail) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "doc.richtext.fill")
                    .font(DeliceTypography.bodySemibold(size: 11))
                    .foregroundStyle(DeliceColors.brandAccent)
                    .accessibilityHidden(true)
                Text(appString(localized: "blog.eyebrow", defaultValue: "FROM THE BLOG"))
                    .font(DeliceTypography.bodySemibold(size: 11))
                    .tracking(2)
                    .foregroundStyle(DeliceColors.brandAccent)
            }
            Text("·").foregroundStyle(DeliceColors.mutedFG)
            Text("^[\(post.readingMinutes) min read](inflect: true)")
                .font(DeliceTypography.body(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
            Spacer()
            Text(post.author)
                .font(DeliceTypography.body(size: 11))
                .italic()
                .foregroundStyle(DeliceColors.mutedFG)
        }
    }
}
