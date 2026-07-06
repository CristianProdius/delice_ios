import SwiftUI
import DesignSystem
import Networking
import AppCore

public struct CatalogListView: View {
    @Bindable var viewModel: CatalogViewModel
    public var onSelect: (CourseSummary) -> Void
    public var tasteProfileViewModel: TasteProfileViewModel?
    public var onRecommendationSelected: (TasteRecommendation) -> Void
    @Environment(SessionStore.self) private var session
    @State private var showsTasteProfile = false

    public init(viewModel: CatalogViewModel,
                tasteProfileViewModel: TasteProfileViewModel? = nil,
                onSelect: @escaping (CourseSummary) -> Void,
                onRecommendationSelected: @escaping (TasteRecommendation) -> Void = { _ in }) {
        self.viewModel = viewModel
        self.tasteProfileViewModel = tasteProfileViewModel
        self.onSelect = onSelect
        self.onRecommendationSelected = onRecommendationSelected
    }

    public var body: some View {
        GeometryReader { proxy in
            let availableWidth = proxy.size.width
            let cardWidth = max(140, (availableWidth - DeliceSpacing.lg * 2 - DeliceSpacing.md) / 2)

            ScrollView {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    PageHeader(
                        title: appString(localized: "tab.catalog", defaultValue: "School"),
                        subtitle: appString(localized: "catalog.headerSubtitle",
                                          defaultValue: "Master the craft of chocolate"),
                        avatarInitials: session.user?.initials,
                        avatarImageURL: session.user?.imageURL
                    )
                    .padding(.top, DeliceSpacing.md)

                    if tasteProfileViewModel != nil {
                        TasteProfileEntryCard {
                            showsTasteProfile = true
                        }
                    }

                    CatalogFiltersView(viewModel: viewModel)

                    Group {
                        if let error = viewModel.errorMessage, viewModel.courses.isEmpty {
                            VStack(spacing: DeliceSpacing.md) {
                                Image(systemName: "wifi.exclamationmark")
                                    .font(DeliceTypography.displayBold(size: 30))
                                    .foregroundStyle(DeliceColors.mutedFG)
                                    .accessibilityHidden(true)
                                Text(error)
                                    .font(DeliceTypography.body())
                                    .foregroundStyle(DeliceColors.secondaryFG)
                                    .multilineTextAlignment(.center)
                                Button(appString(localized: "common.retry", defaultValue: "Retry")) {
                                    Task { await viewModel.loadCourses() }
                                }
                                .buttonStyle(DeliceButtonStyle.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, DeliceSpacing.xxl)
                        } else if viewModel.courses.isEmpty {
                            // Render skeletons immediately on first appear so there's no empty
                            // frame between init and the loading task.
                            gridContent {
                                ForEach(0..<6, id: \.self) { _ in
                                    CourseCardSkeleton(width: cardWidth)
                                }
                            }
                        } else if viewModel.filteredCourses.isEmpty {
                            VStack(spacing: DeliceSpacing.md) {
                                Image(systemName: "magnifyingglass")
                                    .font(DeliceTypography.displayBold(size: 30))
                                    .foregroundStyle(DeliceColors.mutedFG)
                                    .accessibilityHidden(true)
                                Text(appString(localized: "catalog.noMatches",
                                            defaultValue: "No courses match your filters."))
                                    .font(DeliceTypography.body())
                                    .foregroundStyle(DeliceColors.secondaryFG)
                                    .multilineTextAlignment(.center)
                                Button(appString(localized: "catalog.clearFilters", defaultValue: "Clear filters")) {
                                    withAnimation(DeliceMotion.standard) { viewModel.clearFilters() }
                                }
                                .buttonStyle(DeliceButtonStyle.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, DeliceSpacing.xxl)
                        } else {
                            gridContent {
                                ForEach(viewModel.filteredCourses) { course in
                                    Button { onSelect(course) } label: {
                                        CourseCardView(course: course, width: cardWidth)
                                    }
                                    .buttonStyle(.pressableCard)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, DeliceSpacing.lg)
                .padding(.bottom, DeliceSpacing.lg)
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .refreshable { await viewModel.loadCourses() }
            .task { if viewModel.courses.isEmpty { await viewModel.loadCourses() } }
            .sheet(isPresented: $showsTasteProfile) {
                if let tasteProfileViewModel {
                    TasteProfileView(
                        viewModel: tasteProfileViewModel,
                        onRecommendationSelected: onRecommendationSelected
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func gridContent<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: DeliceSpacing.md),
                GridItem(.flexible(), spacing: DeliceSpacing.md)
            ],
            spacing: DeliceSpacing.md
        ) {
            content()
        }
    }
}
