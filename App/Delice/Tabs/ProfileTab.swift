import SwiftUI
import AppCore
import AuthFeature
import ProfileFeature
import DesignSystem

struct ProfileTab: View {
    @Environment(SessionStore.self) private var session
    @Environment(LocaleStore.self) private var locale
    @Environment(AppearanceStore.self) private var appearance

    var body: some View {
        NavigationStack {
            ProfileView(viewModel: ProfileViewModel(
                session: session,
                locale: locale,
                appearance: appearance,
                auth: AuthService(api: Container.shared.app.api)
            ))
            .navigationTitle(appString(localized: "tab.profile", defaultValue: "Profile"))
        }
    }
}
