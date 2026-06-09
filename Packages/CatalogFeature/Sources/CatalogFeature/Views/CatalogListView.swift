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
            ScrollView {
                VStack(spacing: 0) {
                    CatalogHero(
                        courseCount: viewModel.courses.count,
                        lessonCount: viewModel.totalLessonCount,
                        topInset: proxy.safeAreaInsets.top
                    )

                    VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                        if viewModel.isLoading && viewModel.courses.isEmpty {
                            LazyVGrid(columns: gridColumns, spacing: DeliceSpacing.md) {
                                ForEach(0..<6, id: \.self) { _ in
                                    CourseCardSkeleton()
                                }
                            }
                        } else if let error = viewModel.errorMessage {
                            VStack(spacing: DeliceSpacing.md) {
                                Image(systemName: "wifi.exclamationmark")
                                    .font(.system(size: 32))
                                    .foregroundStyle(DeliceColors.mutedFG)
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
                            LazyVGrid(columns: gridColumns, spacing: DeliceSpacing.md) {
                                ForEach(viewModel.courses) { course in
                                    Button { onSelect(course) } label: {
                                        CourseCardView(course: course)
                                    }
                                    .buttonStyle(.pressableCard)
                                }
                            }
                        }
                    }
                    .padding(DeliceSpacing.lg)
                }
            }
            .background(DeliceColors.background.ignoresSafeArea())
            .ignoresSafeArea(edges: .top)
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .refreshable { await viewModel.loadCourses() }
            .task { if viewModel.courses.isEmpty { await viewModel.loadCourses() } }
        }
    }

    private var gridColumns: [GridItem] {
        [GridItem(.flexible(), spacing: DeliceSpacing.md),
         GridItem(.flexible(), spacing: DeliceSpacing.md)]
    }
}
