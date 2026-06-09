import SwiftUI
import AppCore
import AuthFeature

struct AppRoot: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        Group {
            if session.isAuthenticated {
                MainTabView()
            } else {
                AuthRootView(
                    api: Container.shared.app.api,
                    session: session,
                    googleClientID: Container.shared.app.environment.googleOAuthClientID
                )
            }
        }
        .animation(.easeOut(duration: 0.25), value: session.isAuthenticated)
    }
}
