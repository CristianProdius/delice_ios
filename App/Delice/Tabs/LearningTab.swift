import SwiftUI
import AppCore
import AIAssistantFeature
import LessonsFeature
import Networking

struct LearningTab: View {
    @Environment(SessionStore.self) private var session
    @Environment(LocaleStore.self) private var locale
    @State private var path = NavigationPath()
    @State private var blogToShow: BlogPostSummary?
    var switchToCatalog: () -> Void
    var switchToChat: () -> Void

    enum Destination: Hashable {
        case lesson(courseId: String, lessonId: String)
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
                onSelect: { enrollment in
                    let next = enrollment.nextLessonId ?? "l1"
                    path.append(Destination.lesson(courseId: enrollment.course.id, lessonId: next))
                },
                onBrowseCatalog: { switchToCatalog() },
                onBlogTap: { blog in
                    blogToShow = blog
                },
                onNotificationTap: { /* notifications surface coming soon */ },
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
                }
            }
            .sheet(item: $blogToShow) { blog in
                if let url = URL(string: "https://delice.academy/blog/\(blog.slug)") {
                    BlogSafariView(url: url)
                }
            }
            .task { await Container.shared.progressOutbox.drain() }
        }
    }
}
