import SwiftUI
import AppCore
import Networking

public struct AuthRootView: View {
    @State private var viewModel: AuthViewModel
    @State private var mode: Mode = .login

    enum Mode { case login, register }

    public init(api: APIClientProtocol, session: SessionStore, googleClientID: String? = nil) {
        _viewModel = State(initialValue: AuthViewModel(
            service: AuthService(api: api),
            session: session,
            googleClientID: googleClientID
        ))
    }

    public var body: some View {
        switch mode {
        case .login:
            LoginView(viewModel: viewModel) { mode = .register }
        case .register:
            RegisterView(viewModel: viewModel) { mode = .login }
        }
    }
}
