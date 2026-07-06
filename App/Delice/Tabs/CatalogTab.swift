import SwiftUI
import AppCore
import CatalogFeature
import LessonsFeature
import Networking

struct CatalogTab: View {
    @Environment(LocaleStore.self) private var locale
    @Binding var pendingDeepLink: AppDeepLink?
    @State private var path = NavigationPath()
    var openDeepLink: (AppDeepLink) -> Void
    var switchToChat: (AIContext) -> Void

    init(pendingDeepLink: Binding<AppDeepLink?> = .constant(nil),
         openDeepLink: @escaping (AppDeepLink) -> Void = { _ in },
         switchToChat: @escaping (AIContext) -> Void = { _ in }) {
        self._pendingDeepLink = pendingDeepLink
        self.openDeepLink = openDeepLink
        self.switchToChat = switchToChat
    }

    enum Destination: Hashable {
        case courseDetail(slug: String)
        case lesson(courseId: String, lessonId: String)
    }

    var body: some View {
        NavigationStack(path: $path) {
            CatalogListView(
                viewModel: CatalogViewModel(
                    service: CatalogService(api: Container.shared.app.api),
                    locale: locale.current.rawValue
                ),
                tasteProfileViewModel: TasteProfileViewModel(
                    api: Container.shared.app.api,
                    locale: locale.current.rawValue
                )
            ) { course in
                path.append(Destination.courseDetail(slug: course.slug))
            } onRecommendationSelected: { recommendation in
                if recommendation.kind == .course {
                    path.append(Destination.courseDetail(slug: recommendation.slug))
                } else {
                    openDeepLink(.product(slug: recommendation.slug))
                }
            }
            .navigationDestination(for: Destination.self) { dest in
                switch dest {
                case .courseDetail(let slug):
                    CourseDetailView(
                        viewModel: CourseDetailViewModel(
                            service: CatalogService(api: Container.shared.app.api),
                            slug: slug, locale: locale.current.rawValue
                        )
                    ) { courseId, lessonId in
                        path.append(Destination.lesson(courseId: courseId, lessonId: lessonId))
                    } onAskAI: { context in
                        switchToChat(context)
                    }
                case .lesson(let cId, let lId):
                    LessonScreen(
                        viewModel: LessonViewModel(
                            service: LessonService(api: Container.shared.app.api),
                            progressOutbox: Container.shared.progressOutbox,
                            courseId: cId, lessonId: lId,
                            locale: locale.current.rawValue
                        ),
                        onNextLesson: { nextId in
                            path.append(Destination.lesson(courseId: cId, lessonId: nextId))
                        }
                    )
                }
            }
            .onAppear { consumePendingDeepLink() }
            .onChange(of: pendingDeepLink) { _, _ in consumePendingDeepLink() }
        }
    }

    private func consumePendingDeepLink() {
        guard let pendingDeepLink else { return }
        switch pendingDeepLink {
        case .course(let slug):
            path = NavigationPath()
            path.append(Destination.courseDetail(slug: slug))
            self.pendingDeepLink = nil
        case .lesson(let courseId, let lessonId):
            path = NavigationPath()
            path.append(Destination.lesson(courseId: courseId, lessonId: lessonId))
            self.pendingDeepLink = nil
        case .product, .cart:
            break
        }
    }
}
