import SwiftUI
import AppCore
import CatalogFeature
import LessonsFeature

struct CatalogTab: View {
    @Environment(LocaleStore.self) private var locale
    @State private var path = NavigationPath()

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
                )
            ) { course in
                path.append(Destination.courseDetail(slug: course.slug))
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
        }
    }
}
