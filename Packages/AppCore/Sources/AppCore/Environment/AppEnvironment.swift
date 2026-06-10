import Foundation
import Networking

public struct AppEnvironment: Sendable {
    public let apiBaseURL: URL
    public let useMockAPI: Bool
    /// Google OAuth 2.0 iOS Client ID, e.g. "1234567890-xyz.apps.googleusercontent.com".
    /// Get one at https://console.cloud.google.com/apis/credentials (App type: iOS, Bundle ID: com.prodius.delice).
    /// When nil, the Google sign-in button shows a "Coming soon" alert.
    public let googleOAuthClientID: String?

    public static let local = AppEnvironment(
        apiBaseURL: URL(string: "https://api.delice.academy")!,
        useMockAPI: true,
        googleOAuthClientID: nil
    )

    public static let production = AppEnvironment(
        apiBaseURL: URL(string: "https://api.delice.academy")!,
        useMockAPI: false,
        googleOAuthClientID: nil  // wire when client ID lands
    )

    public init(apiBaseURL: URL, useMockAPI: Bool, googleOAuthClientID: String? = nil) {
        self.apiBaseURL = apiBaseURL
        self.useMockAPI = useMockAPI
        self.googleOAuthClientID = googleOAuthClientID
    }
}

public final class AppContainer: @unchecked Sendable {
    public let environment: AppEnvironment
    public let tokenStore: TokenStore
    public let api: APIClientProtocol
    public let session: SessionStore
    public let locale: LocaleStore
    public let appearance: AppearanceStore
    public let cart: CartStore

    public init(environment: AppEnvironment = .production) {
        self.environment = environment
        let keychain = KeychainTokenStore()
        self.tokenStore = keychain
        if environment.useMockAPI {
            self.api = MockAPIClient()
        } else {
            let refresher = TokenRefresher(baseURL: environment.apiBaseURL, tokenStore: keychain)
            self.api = APIClient(
                baseURL: environment.apiBaseURL,
                tokenStore: keychain,
                tokenRefresher: refresher
            )
        }
        self.session = SessionStore(tokenStore: keychain)
        self.locale = LocaleStore()
        self.appearance = AppearanceStore()
        self.cart = CartStore()
    }
}
