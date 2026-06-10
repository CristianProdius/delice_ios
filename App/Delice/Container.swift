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
        #if DEBUG
        // In DEBUG builds you can flip to `.local` to use the in-memory MockAPIClient
        // for fast iteration (no network, deterministic fixtures). Default is
        // `.production` so previews/screenshots match the real backend.
        let env = AppEnvironment.production
        #else
        let env = AppEnvironment.production
        #endif
        let app = AppContainer(environment: env)
        self.app = app
        let model = try! ModelContainer(for: ProgressPendingItem.self)
        self.modelContainer = model
        self.progressOutbox = ProgressOutbox(container: model,
                                             service: LessonService(api: app.api))
    }
}
