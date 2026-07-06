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
    @State private var locale: LocaleStore

    init(container: Container) {
        self.container = container
        _appearance = State(initialValue: container.app.appearance)
        _locale = State(initialValue: container.app.locale)
    }

    var body: some View {
        AppRoot()
            .environment(container.app.session)
            .environment(locale)
            .environment(appearance)
            .environment(container.app.cart)
            .environment(\.locale, Locale(identifier: locale.current.rawValue))
            .modelContainer(container.modelContainer)
            .preferredColorScheme(appearance.current.colorScheme)
            // Rebuild the whole tree when the language changes so every `appString(localized:)`
            // re-resolves against the newly-selected language bundle (set in LocaleStore).
            .id(locale.current)
    }
}
