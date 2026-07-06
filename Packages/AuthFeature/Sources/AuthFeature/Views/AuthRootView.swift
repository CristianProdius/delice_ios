import SwiftUI
import AppCore
import Networking

public struct AuthRootView: View {
    @State private var viewModel: AuthViewModel
    @State private var mode: Mode = .welcome

    enum Mode { case welcome, login, register }

    public init(api: APIClientProtocol, session: SessionStore, googleClientID: String? = nil) {
        _viewModel = State(initialValue: AuthViewModel(
            service: AuthService(api: api),
            session: session,
            googleClientID: googleClientID
        ))
    }

    public var body: some View {
        Group {
            switch mode {
            case .welcome:
                WelcomeView(
                    onLogin: { mode = .login },
                    onSignUp: { mode = .register }
                )
            case .login:
                LoginView(
                    viewModel: viewModel,
                    onBack: { mode = .welcome },
                    onSignUpTap: { mode = .register }
                )
            case .register:
                RegisterView(
                    viewModel: viewModel,
                    onBack: { mode = .welcome },
                    onBackToLogin: { mode = .login }
                )
            }
        }
        .animation(.easeOut(duration: 0.25), value: mode)
    }
}
