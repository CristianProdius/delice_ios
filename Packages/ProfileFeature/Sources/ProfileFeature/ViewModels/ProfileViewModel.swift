import Foundation
import Observation
import AppCore
import AuthFeature
import Networking

@MainActor
@Observable
public final class ProfileViewModel {
    public var user: User? { session.user }
    public var selectedLocale: AppLocale {
        get { locale.current }
        set { locale.current = newValue }
    }

    private let session: SessionStore
    private let locale: LocaleStore
    private let auth: AuthServicing

    public init(session: SessionStore, locale: LocaleStore, auth: AuthServicing) {
        self.session = session
        self.locale = locale
        self.auth = auth
    }

    public func signOut() async {
        // Best-effort server logout; clear locally regardless.
        try? await auth.logout()
        await session.clear()
    }
}
