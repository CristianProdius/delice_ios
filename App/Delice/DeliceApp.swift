import SwiftUI
import SwiftData
import AppCore

@main
struct DeliceApp: App {
    private let container = Container.shared

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .environment(container.app.session)
                .environment(container.app.locale)
                .modelContainer(container.modelContainer)
        }
    }
}
