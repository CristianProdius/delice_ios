import Foundation
import Networking

public struct AppEnvironment: Sendable {
    public let apiBaseURL: URL
    public let useMockAPI: Bool

    public static let local = AppEnvironment(
        apiBaseURL: URL(string: "https://api.delice.academy")!,
        useMockAPI: true
    )

    public init(apiBaseURL: URL, useMockAPI: Bool) {
        self.apiBaseURL = apiBaseURL
        self.useMockAPI = useMockAPI
    }
}

public final class AppContainer: @unchecked Sendable {
    public let environment: AppEnvironment
    public let tokenStore: TokenStore
    public let api: APIClientProtocol
    public let session: SessionStore
    public let locale: LocaleStore

    public init(environment: AppEnvironment = .local) {
        self.environment = environment
        let keychain = KeychainTokenStore()
        self.tokenStore = keychain
        if environment.useMockAPI {
            self.api = MockAPIClient()
        } else {
            self.api = APIClient(baseURL: environment.apiBaseURL, tokenStore: keychain)
        }
        self.session = SessionStore(tokenStore: keychain)
        self.locale = LocaleStore()
    }
}
