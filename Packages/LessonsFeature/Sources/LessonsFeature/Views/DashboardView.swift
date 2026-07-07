import SwiftUI
import DesignSystem
import Networking

public struct DashboardView: View {
    @Bindable var viewModel: DashboardViewModel
    var userFirstName: String?
    var userInitials: String?
    var userImageURL: URL?
    public var onSelect: (EnrolledCourse) -> Void
    public var onBrowseCatalog: () -> Void
    public var onBlogTap: (BlogPostSummary) -> Void
    public var onCourseTap: (CourseSummary) -> Void
    public var onNotificationTap: () -> Void
    /// Optional slot for a feature card injected from the app target (e.g. AI assistant).
    /// Kept as `AnyView?` to avoid coupling LessonsFeature to higher-level feature modules.
    public var aiCard: AnyView?

    public init(viewModel: DashboardViewModel,
                userFirstName: String?,
                userInitials: String? = nil,
                userImageURL: URL? = nil,
                onSelect: @escaping (EnrolledCourse) -> Void,
                onBrowseCatalog: @escaping () -> Void,
                onBlogTap: @escaping (BlogPostSummary) -> Void = { _ in },
                onCourseTap: @escaping (CourseSummary) -> Void = { _ in },
                onNotificationTap: @escaping () -> Void = {},
                aiCard: AnyView? = nil) {
        self.viewModel = viewModel
        self.userFirstName = userFirstName
        self.userInitials = userInitials
        self.userImageURL = userImageURL
        self.onSelect = onSelect
        self.onBrowseCatalog = onBrowseCatalog
        self.onBlogTap = onBlogTap
        self.onCourseTap = onCourseTap
        self.onNotificationTap = onNotificationTap
        self.aiCard = aiCard
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let cardWidth = max(width - DeliceSpacing.lg * 2, 0)

            ScrollView {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    DashboardHeader(
                        firstName: userFirstName,
                        initials: userInitials,
                        imageURL: userImageURL,
                        onNotificationTap: onNotificationTap
                    )
                    .padding(.top, DeliceSpacing.md)

                    if let blog = viewModel.featuredBlog {
                        FeaturedBlogCard(post: blog, width: cardWidth) {
                            onBlogTap(blog)
                        }
                    }

                    if viewModel.isLoading && viewModel.enrollments.isEmpty {
                        loadingPlaceholders
                    } else if let err = viewModel.errorMessage {
                        errorState(err)
                    } else if viewModel.enrollments.isEmpty {
                        emptyState
                    } else {
                        if let cont = viewModel.continueCourse {
                            ContinueLearningCard(item: cont) { onSelect(cont) }
                        }

                        if let aiCard {
                            aiCard
                        }

                        DashboardStatsRow(
                            enrolledCount: viewModel.enrolledCount,
                            completedLessons: viewModel.completedLessons,
                            totalLessons: viewModel.totalLessons,
                            overallPercent: viewModel.overallPercent
                        )

                        sectionHeader

                        LazyVStack(spacing: DeliceSpacing.md) {
                            ForEach(viewModel.enrollments) { item in
                                Button { onSelect(item) } label: {
                                    EnrolledCourseRow(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, DeliceSpacing.lg)
                .padding(.bottom, DeliceSpacing.lg)
                .frame(width: width, alignment: .leading)
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .refreshable { await viewModel.load() }
            .task { if viewModel.enrollments.isEmpty { await viewModel.load() } }
        }
    }

    private var loadingPlaceholders: some View {
        LazyVStack(spacing: DeliceSpacing.md) {
            ForEach(0..<3, id: \.self) { _ in
                EnrolledCourseRowSkeleton()
            }
        }
    }

    private var sectionHeader: some View {
        HStack {
            Text(appString(localized: "dashboard.yourCourses",
                        defaultValue: "Your courses"))
                .font(DeliceTypography.displayBold(size: 20))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Spacer()
            Text("\(viewModel.enrollments.count)")
                .font(DeliceTypography.bodySemibold(size: 13))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.18)))
        }
        .padding(.top, DeliceSpacing.sm)
    }

    @ViewBuilder
    private func errorState(_ err: String) -> some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "wifi.exclamationmark")
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(err)
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(appString(localized: "common.retry", defaultValue: "Retry")) {
                Task { await viewModel.load() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
            VStack(spacing: DeliceSpacing.sm) {
                Image(systemName: "graduationcap")
                    .font(DeliceTypography.displayBold(size: 30))
                    .foregroundStyle(DeliceColors.brandAccent)
                    .accessibilityHidden(true)
                Text(appString(localized: "dashboard.noCoursesTitle",
                            defaultValue: "Start your chocolate journey"))
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .multilineTextAlignment(.center)
                Text(appString(localized: "dashboard.noCourses",
                            defaultValue: "Browse courses below or read from the journal while you decide."))
                    .font(DeliceTypography.body())
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .multilineTextAlignment(.center)
                Button(appString(localized: "dashboard.browseCourses",
                              defaultValue: "Browse courses")) {
                    onBrowseCatalog()
                }
                .buttonStyle(DeliceButtonStyle.primary)
                .padding(.top, DeliceSpacing.xs)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, DeliceSpacing.lg)

            if let aiCard { aiCard }

            if !viewModel.discoverCourses.isEmpty {
                discoverSection
            }

            if !viewModel.recentBlogs.isEmpty {
                journalSection
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var discoverSection: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            sectionEyebrow(appString(localized: "dashboard.discoverEyebrow",
                                  defaultValue: "DISCOVER"))
            Text(appString(localized: "dashboard.popularCourses",
                        defaultValue: "Popular courses"))
                .font(DeliceTypography.displayBold(size: 20))
                .foregroundStyle(DeliceColors.brandPrimaryText)

            LazyVStack(spacing: DeliceSpacing.sm) {
                ForEach(viewModel.discoverCourses) { course in
                    Button { onCourseTap(course) } label: {
                        DiscoverCourseRow(course: course)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            sectionEyebrow(appString(localized: "dashboard.journalEyebrow",
                                  defaultValue: "FROM THE JOURNAL"))
            Text(appString(localized: "dashboard.recentReads",
                        defaultValue: "Recent reads"))
                .font(DeliceTypography.displayBold(size: 20))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            LazyVStack(spacing: DeliceSpacing.sm) {
                ForEach(viewModel.recentBlogs) { post in
                    FeaturedBlogCard(post: post) { onBlogTap(post) }
                }
            }
        }
    }

    private func sectionEyebrow(_ text: String) -> some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(DeliceColors.brandAccent)
                .frame(width: 18, height: 1.5)
            Text(text)
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2.5)
        }
    }
}

private struct DiscoverCourseRow: View {
    let course: CourseSummary

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            AsyncImage(url: course.imageURL) { phase in
                Group {
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    case .empty, .failure:
                        LinearGradient(
                            colors: [DeliceColors.brandAccent.opacity(0.4), DeliceColors.brandPrimary],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    @unknown default: DeliceColors.cardSurface
                    }
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

            VStack(alignment: .leading, spacing: 4) {
                Text(course.title)
                    .font(DeliceTypography.bodySemibold(size: 14))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if let s = course.shortDescription {
                    Text(s)
                        .font(DeliceTypography.body(size: 11))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
        }
        .padding(DeliceSpacing.sm + 2)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }
}
