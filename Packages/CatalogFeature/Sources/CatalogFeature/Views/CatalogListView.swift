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
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                Text(String(localized: "catalog.title", defaultValue: "School"))
                    .font(DeliceTypography.displayBold(size: 32))
                    .foregroundStyle(DeliceColors.brandPrimary)

                if viewModel.isLoading && viewModel.courses.isEmpty {
                    ProgressView().frame(maxWidth: .infinity).padding(.top, DeliceSpacing.xxl)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: DeliceSpacing.md) {
                        Text(error).foregroundStyle(DeliceColors.destructive)
                        Button("Retry") { Task { await viewModel.loadCourses() } }
                            .buttonStyle(DeliceButtonStyle.secondary)
                    }
                    .frame(maxWidth: .infinity).padding(.top, DeliceSpacing.xxl)
                } else {
                    LazyVStack(spacing: DeliceSpacing.lg) {
                        ForEach(viewModel.courses) { course in
                            Button { onSelect(course) } label: {
                                CourseCardView(course: course)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
        .refreshable { await viewModel.loadCourses() }
        .task { if viewModel.courses.isEmpty { await viewModel.loadCourses() } }
    }
}
