import Foundation
import AppCore
import SwiftData
import LessonsFeature
import Networking

@MainActor
final class Container {
    static let shared = Container()

    let app: AppContainer
    let modelContainer: ModelContainer
    let progressOutbox: ProgressOutbox

    private init() {
        let app = AppContainer(environment: .local)
        self.app = app
        let model = try! ModelContainer(for: ProgressPendingItem.self)
        self.modelContainer = model
        self.progressOutbox = ProgressOutbox(container: model,
                                             service: LessonService(api: app.api))
    }
}
