import SwiftUI
import DesignSystem
import Networking

public struct DashboardView: View {
    @Bindable var viewModel: DashboardViewModel
    var userFirstName: String?
    public var onSelect: (EnrolledCourse) -> Void
    public var onBrowseCatalog: () -> Void
    public var onBlogTap: (BlogPostSummary) -> Void
    public var onNotificationTap: () -> Void
    /// Optional slot for a feature card injected from the app target (e.g. AI assistant).
    /// Kept as `AnyView?` to avoid coupling LessonsFeature to higher-level feature modules.
    public var aiCard: AnyView?

    public init(viewModel: DashboardViewModel,
                userFirstName: String?,
                onSelect: @escaping (EnrolledCourse) -> Void,
                onBrowseCatalog: @escaping () -> Void,
                onBlogTap: @escaping (BlogPostSummary) -> Void = { _ in },
                onNotificationTap: @escaping () -> Void = {},
                aiCard: AnyView? = nil) {
        self.viewModel = viewModel
        self.userFirstName = userFirstName
        self.onSelect = onSelect
        self.onBrowseCatalog = onBrowseCatalog
        self.onBlogTap = onBlogTap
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
            Text(String(localized: "dashboard.yourCourses",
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
                .font(.system(size: 32))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(err)
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(String(localized: "common.retry", defaultValue: "Retry")) {
                Task { await viewModel.load() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
    }

    private var emptyState: some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "graduationcap")
                .font(.system(size: 44))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
            Text(String(localized: "dashboard.noCoursesTitle",
                        defaultValue: "No courses yet"))
                .font(DeliceTypography.displayBold(size: 22))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Text(String(localized: "dashboard.noCourses",
                        defaultValue: "Enroll in your first course to start your chocolate journey."))
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(String(localized: "dashboard.browseCourses",
                          defaultValue: "Browse courses")) {
                onBrowseCatalog()
            }
            .buttonStyle(DeliceButtonStyle.primary)
            .padding(.top, DeliceSpacing.sm)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
        .padding(.horizontal, DeliceSpacing.lg)
    }
}
