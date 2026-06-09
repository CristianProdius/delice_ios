import XCTest
@testable import AuthFeature
import Networking
import AppCore

final class AuthViewModelTests: XCTestCase {
    private func makeIsolatedDefaults() -> UserDefaults {
        let suite = "AuthViewModelTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @MainActor
    func testLoginSetsSession() async {
        let api = MockAPIClient()
        let store = SessionStore(tokenStore: InMemoryTokenStore(), userDefaults: makeIsolatedDefaults())
        let vm = AuthViewModel(service: AuthService(api: api), session: store)
        vm.email = "demo@delice.academy"
        vm.password = "password123"
        await vm.submitLogin()
        XCTAssertNotNil(store.user)
        XCTAssertEqual(store.user?.email, "demo@delice.academy")
    }

    @MainActor
    func testInvalidEmailDoesNotSubmit() async {
        let api = MockAPIClient()
        let store = SessionStore(tokenStore: InMemoryTokenStore(), userDefaults: makeIsolatedDefaults())
        let vm = AuthViewModel(service: AuthService(api: api), session: store)
        vm.email = "not-an-email"
        vm.password = "x"
        await vm.submitLogin()
        XCTAssertNil(store.user)
        XCTAssertNotNil(vm.errorMessage)
    }
}
