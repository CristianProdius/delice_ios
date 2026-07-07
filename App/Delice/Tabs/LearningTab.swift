import SwiftUI
import AppCore
import AIAssistantFeature
import LessonsFeature
import Networking

struct LearningTab: View {
    @Environment(SessionStore.self) private var session
    @Environment(LocaleStore.self) private var locale
    @Binding var pendingDeepLink: AppDeepLink?
    @State private var path = NavigationPath()
    @State private var showNotifications = false
    var switchToCatalog: () -> Void
    var switchToChat: () -> Void

    init(pendingDeepLink: Binding<AppDeepLink?> = .constant(nil),
         switchToCatalog: @escaping () -> Void,
         switchToChat: @escaping () -> Void) {
        self._pendingDeepLink = pendingDeepLink
        self.switchToCatalog = switchToCatalog
        self.switchToChat = switchToChat
    }

    enum Destination: Hashable {
        case lesson(courseId: String, lessonId: String)
        case blogPost(slug: String)
    }

    var body: some View {
        NavigationStack(path: $path) {
            DashboardView(
                viewModel: DashboardViewModel(
                    service: DashboardService(api: Container.shared.app.api),
                    api: Container.shared.app.api,
                    locale: locale.current.rawValue
                ),
                userFirstName: session.user?.firstName,
                userInitials: session.user?.initials,
                userImageURL: session.user?.imageURL,
                onSelect: { enrollment in
                    let next = enrollment.nextLessonId ?? "l1"
                    path.append(Destination.lesson(courseId: enrollment.course.id, lessonId: next))
                },
                onBrowseCatalog: { switchToCatalog() },
                onBlogTap: { blog in
                    path.append(Destination.blogPost(slug: blog.slug))
                },
                onCourseTap: { _ in switchToCatalog() },
                onNotificationTap: { showNotifications = true },
                aiCard: AnyView(
                    AIAssistantCard {
                        switchToChat()
                    }
                )
            )
            .navigationDestination(for: Destination.self) { dest in
                switch dest {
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
                case .blogPost(let slug):
                    BlogPostView(
                        viewModel: BlogPostViewModel(
                            api: Container.shared.app.api,
                            slug: slug,
                            locale: locale.current.rawValue
                        )
                    )
                }
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsView()
            }
            .task { await Container.shared.progressOutbox.drain() }
            .onAppear { consumePendingDeepLink() }
            .onChange(of: pendingDeepLink) { _, _ in consumePendingDeepLink() }
        }
    }

    private func consumePendingDeepLink() {
        guard let pendingDeepLink else { return }
        switch pendingDeepLink {
        case .lesson(let courseId, let lessonId):
            path = NavigationPath()
            path.append(Destination.lesson(courseId: courseId, lessonId: lessonId))
            self.pendingDeepLink = nil
        case .course, .product, .cart:
            break
        }
    }
}
