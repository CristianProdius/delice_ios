import SwiftUI
import AuthenticationServices
import Networking
import DesignSystem

public struct AppleSignInButtonView: View {
    public var onAuthorized: (AppleLoginRequest) async -> Void
    public var onError: ((String) -> Void)?

    @State private var currentNonce: String?
    @Environment(\.colorScheme) private var scheme

    public init(onAuthorized: @escaping (AppleLoginRequest) async -> Void,
                onError: ((String) -> Void)? = nil) {
        self.onAuthorized = onAuthorized
        self.onError = onError
    }

    public var body: some View {
        SignInWithAppleButton(.signIn) { request in
            request.requestedScopes = [.fullName, .email]
            let nonce = AppleNonce.random()
            currentNonce = nonce
            request.nonce = AppleNonce.sha256(nonce)
        } onCompletion: { result in
            handle(result)
        }
        .signInWithAppleButtonStyle(scheme == .dark ? .white : .black)
        .frame(height: 50)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
    }

    private func handle(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .failure(let error):
            #if canImport(AuthenticationServices)
            if let asError = error as? ASAuthorizationError, asError.code == .canceled {
                return
            }
            #endif
            onError?(error.localizedDescription)
            return
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential,
                  let tokenData = credential.identityToken,
                  let token = String(data: tokenData, encoding: .utf8)
            else { return }
            let codeString: String? = credential.authorizationCode.flatMap {
                String(data: $0, encoding: .utf8)
            }
            let payload = AppleLoginRequest(
                identityToken: token,
                authorizationCode: codeString,
                nonce: currentNonce,
                firstName: credential.fullName?.givenName,
                lastName: credential.fullName?.familyName,
                email: credential.email
            )
            Task { await onAuthorized(payload) }
        }
    }
}
