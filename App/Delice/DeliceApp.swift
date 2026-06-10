import SwiftUI
import SwiftData
import AppCore

@main
struct DeliceApp: App {
    private let container = Container.shared

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}

private struct RootView: View {
    let container: Container
    @State private var appearance: AppearanceStore

    init(container: Container) {
        self.container = container
        _appearance = State(initialValue: container.app.appearance)
    }

    var body: some View {
        AppRoot()
            .environment(container.app.session)
            .environment(container.app.locale)
            .environment(appearance)
            .environment(container.app.cart)
            .modelContainer(container.modelContainer)
            .preferredColorScheme(appearance.current.colorScheme)
    }
}
