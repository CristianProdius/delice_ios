import Foundation
#if canImport(AuthenticationServices) && canImport(UIKit)
import AuthenticationServices
import UIKit
#endif
import CryptoKit

public struct GoogleAuthCode: Sendable {
    public let authCode: String
    public let codeVerifier: String
    public let redirectURI: String
}

public enum GoogleAuthError: Error, LocalizedError {
    case notConfigured
    case userCancelled
    case invalidCallback
    case other(String)

    public var errorDescription: String? {
        switch self {
        case .notConfigured:    "Google sign-in isn't configured. Set googleOAuthClientID in AppEnvironment."
        case .userCancelled:    "Sign in cancelled."
        case .invalidCallback:  "Google returned an unexpected response."
        case .other(let m):     m
        }
    }
}

/// PKCE-based Google OAuth flow using ASWebAuthenticationSession (no third-party SDK).
public final class GoogleOAuthClient: NSObject, @unchecked Sendable {
    private let clientID: String
    public let redirectURI: String

    public init(clientID: String) {
        self.clientID = clientID
        // Google's iOS OAuth redirect URI convention: reversed client ID + ":/oauth2redirect"
        let reversed = clientID
            .components(separatedBy: ".")
            .reversed()
            .joined(separator: ".")
        self.redirectURI = "\(reversed):/oauth2redirect"
    }

    public func signIn() async throws -> GoogleAuthCode {
        #if canImport(AuthenticationServices) && canImport(UIKit)
        let verifier = Self.generateCodeVerifier()
        let challenge = Self.codeChallenge(for: verifier)
        let state = Self.randomString(length: 24)

        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "openid email profile"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "state", value: state)
        ]
        guard let authURL = components.url else { throw GoogleAuthError.other("Bad auth URL") }

        let scheme = String(redirectURI.split(separator: ":").first ?? "")

        #if DEBUG && canImport(UIKit)
        let registered = (Bundle.main.infoDictionary?["CFBundleURLTypes"] as? [[String: Any]])?
            .flatMap { ($0["CFBundleURLSchemes"] as? [String]) ?? [] } ?? []
        assert(registered.contains(scheme),
               "Google OAuth redirect scheme '\(scheme)' is not registered in Info.plist CFBundleURLTypes. " +
               "ASWebAuthenticationSession will silently fail. " +
               "Add the scheme via the INFOPLIST_KEY_CFBundleURLTypes build setting or a custom Info.plist.")
        #endif

        let callbackURL: URL = try await withCheckedThrowingContinuation { (cont: CheckedContinuation<URL, Error>) in
            let session = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: scheme
            ) { url, error in
                if let url {
                    cont.resume(returning: url)
                } else if let nsError = error as NSError?,
                          nsError.domain == ASWebAuthenticationSessionError.errorDomain,
                          nsError.code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                    cont.resume(throwing: GoogleAuthError.userCancelled)
                } else {
                    cont.resume(throwing: error ?? GoogleAuthError.invalidCallback)
                }
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            if !session.start() {
                cont.resume(throwing: GoogleAuthError.other("Failed to start auth session"))
            }
        }

        guard let comps = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false),
              let items = comps.queryItems,
              let code = items.first(where: { $0.name == "code" })?.value,
              let returnedState = items.first(where: { $0.name == "state" })?.value,
              returnedState == state
        else {
            throw GoogleAuthError.invalidCallback
        }

        return GoogleAuthCode(authCode: code, codeVerifier: verifier, redirectURI: redirectURI)
        #else
        throw GoogleAuthError.other("Google OAuth requires UIKit + AuthenticationServices")
        #endif
    }

    // MARK: - PKCE helpers

    private static func generateCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, 32, &bytes)
        return Data(bytes).base64URLEncoded
    }

    private static func codeChallenge(for verifier: String) -> String {
        let hash = SHA256.hash(data: Data(verifier.utf8))
        return Data(hash).base64URLEncoded
    }

    private static func randomString(length: Int) -> String {
        // Use base64URL-encoded CSPRNG bytes for the OAuth state nonce.
        var bytes = [UInt8](repeating: 0, count: max(16, (length * 3) / 4 + 1))
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let encoded = Data(bytes).base64URLEncoded
        return String(encoded.prefix(length))
    }
}

#if canImport(AuthenticationServices) && canImport(UIKit)
extension GoogleOAuthClient: ASWebAuthenticationPresentationContextProviding {
    public func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes
        if let scene = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
           let window = scene.windows.first(where: \.isKeyWindow) ?? scene.windows.first {
            return window
        }
        return ASPresentationAnchor()
    }
}
#endif

private extension Data {
    var base64URLEncoded: String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
