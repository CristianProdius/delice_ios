import SwiftUI
import AppCore
import AuthFeature
import ProfileFeature

struct ProfileTab: View {
    @Environment(SessionStore.self) private var session
    @Environment(LocaleStore.self) private var locale

    var body: some View {
        NavigationStack {
            ProfileView(viewModel: ProfileViewModel(
                session: session,
                locale: locale,
                auth: AuthService(api: Container.shared.app.api)
            ))
            .navigationTitle(String(localized: "tab.profile", defaultValue: "Profile"))
        }
    }
}
