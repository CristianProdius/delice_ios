import SwiftUI
import DesignSystem
import Networking

public struct CatalogListView: View {
    @Bindable var viewModel: CatalogViewModel
    public var onSelect: (CourseSummary) -> Void

    public init(viewModel: CatalogViewModel, onSelect: @escaping (CourseSummary) -> Void) {
        self.viewModel = viewModel
        self.onSelect = onSelect
    }

    public var body: some View {
        GeometryReader { proxy in
            let availableWidth = proxy.size.width
            let cardWidth = max(140, (availableWidth - DeliceSpacing.lg * 2 - DeliceSpacing.md) / 2)

            ScrollView {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    PageHeader(
                        title: String(localized: "tab.catalog", defaultValue: "School"),
                        subtitle: String(localized: "catalog.headerSubtitle",
                                          defaultValue: "Master the craft of chocolate")
                    ) {
                        HeaderIconButton(
                            systemName: "magnifyingglass",
                            accessibilityLabel: String(localized: "common.search", defaultValue: "Search"),
                            action: { /* TODO Batch 2 */ }
                        )
                    }
                    .padding(.top, DeliceSpacing.md)

                    Group {
                        if viewModel.isLoading && viewModel.courses.isEmpty {
                            gridContent {
                                ForEach(0..<6, id: \.self) { _ in
                                    CourseCardSkeleton(width: cardWidth)
                                }
                            }
                        } else if let error = viewModel.errorMessage {
                            VStack(spacing: DeliceSpacing.md) {
                                Image(systemName: "wifi.exclamationmark")
                                    .font(.system(size: 32))
                                    .foregroundStyle(DeliceColors.mutedFG)
                                    .accessibilityHidden(true)
                                Text(error)
                                    .font(DeliceTypography.body())
                                    .foregroundStyle(DeliceColors.secondaryFG)
                                    .multilineTextAlignment(.center)
                                Button(String(localized: "common.retry", defaultValue: "Retry")) {
                                    Task { await viewModel.loadCourses() }
                                }
                                .buttonStyle(DeliceButtonStyle.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, DeliceSpacing.xxl)
                        } else {
                            gridContent {
                                ForEach(viewModel.courses) { course in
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
