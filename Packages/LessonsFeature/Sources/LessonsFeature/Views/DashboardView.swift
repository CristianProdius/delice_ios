import SwiftUI
import DesignSystem
import Networking

public struct DashboardView: View {
    @Bindable var viewModel: DashboardViewModel
    var userFirstName: String?
    public var onSelect: (EnrolledCourse) -> Void
    public var onBrowseCatalog: () -> Void

    public init(viewModel: DashboardViewModel, userFirstName: String?,
                onSelect: @escaping (EnrolledCourse) -> Void,
                onBrowseCatalog: @escaping () -> Void) {
        self.viewModel = viewModel
        self.userFirstName = userFirstName
        self.onSelect = onSelect
        self.onBrowseCatalog = onBrowseCatalog
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                    Text(greeting)
                        .font(DeliceTypography.displayBold(size: 28))
                        .foregroundStyle(DeliceColors.brandPrimary)
                    Text(String(localized: "dashboard.continueJourney",
                                defaultValue: "Continue your journey."))
                        .font(DeliceTypography.body(size: 15))
                        .foregroundStyle(DeliceColors.secondaryFG)
                }

                if viewModel.isLoading && viewModel.enrollments.isEmpty {
                    ProgressView().frame(maxWidth: .infinity)
                } else if let err = viewModel.errorMessage {
                    Text(err).foregroundStyle(DeliceColors.destructive)
                } else if viewModel.enrollments.isEmpty {
                    emptyState
                } else {
                    overall
                    LazyVStack(spacing: DeliceSpacing.md) {
                        ForEach(viewModel.enrollments) { item in
                            Button { onSelect(item) } label: { EnrolledCourseRow(item: item) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
        .refreshable { await viewModel.load() }
        .task { if viewModel.enrollments.isEmpty { await viewModel.load() } }
    }

    private var greeting: String {
        if let first = userFirstName, !first.isEmpty {
            return String(localized: "dashboard.welcomeBackName",
                          defaultValue: "Welcome back, \(first)")
        }
        return String(localized: "dashboard.welcomeBack", defaultValue: "Welcome back")
    }

    @ViewBuilder
    private var overall: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(String(localized: "dashboard.overall",
                            defaultValue: "Overall progress"))
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.mutedFG)
                Text("\(Int(viewModel.overallPercent))%")
                    .font(DeliceTypography.displayBold(size: 24))
                    .foregroundStyle(DeliceColors.brandPrimary)
            }
            Spacer()
            ProgressRing(progress: viewModel.overallPercent / 100, size: 56)
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: DeliceSpacing.md) {
            Text(String(localized: "dashboard.noCourses",
                        defaultValue: "You're not enrolled in any courses yet."))
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(String(localized: "dashboard.browseCourses",
                          defaultValue: "Browse courses")) { onBrowseCatalog() }
                .buttonStyle(DeliceButtonStyle.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
    }
}
