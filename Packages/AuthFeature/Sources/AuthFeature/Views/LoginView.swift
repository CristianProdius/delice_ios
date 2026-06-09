import SwiftUI
import DesignSystem

public struct LoginView: View {
    @Bindable var viewModel: AuthViewModel
    var onSignUpTap: () -> Void

    public init(viewModel: AuthViewModel, onSignUpTap: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onSignUpTap = onSignUpTap
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: DeliceSpacing.xl) {
                AuthBrandHeader(subtitle: String(localized: "auth.welcomeBack", defaultValue: "Welcome back to your chocolate journey."))
                    .padding(.top, DeliceSpacing.xxl)

                VStack(spacing: DeliceSpacing.md) {
                    TextField("Email", text: $viewModel.email)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        #endif
                        .font(DeliceTypography.body())
                        .padding(DeliceSpacing.md)
                        .background(DeliceColors.cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

                    SecureField("Password", text: $viewModel.password)
                        #if os(iOS)
                        .textContentType(.password)
                        #endif
                        .font(DeliceTypography.body())
                        .padding(DeliceSpacing.md)
                        .background(DeliceColors.cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(DeliceTypography.body(size: 13))
                            .foregroundStyle(DeliceColors.destructive)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        Task { await viewModel.submitLogin() }
                    } label: {
                        if viewModel.isSubmitting { ProgressView().tint(.white) }
                        else { Text(String(localized: "auth.signIn", defaultValue: "Sign in")) }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(viewModel.isSubmitting)
                }

                HStack {
                    Rectangle().fill(DeliceColors.separator).frame(height: 1)
                    Text(String(localized: "auth.or", defaultValue: "or"))
                        .font(DeliceTypography.body(size: 13))
                        .foregroundStyle(DeliceColors.mutedFG)
                    Rectangle().fill(DeliceColors.separator).frame(height: 1)
                }

                AppleSignInButtonView { payload in
                    await viewModel.submitApple(payload: payload)
                }

                Button(action: onSignUpTap) {
                    Text(String(localized: "auth.noAccountCTA", defaultValue: "Don't have an account? Sign up"))
                        .font(DeliceTypography.bodyMedium(size: 14))
                        .foregroundStyle(DeliceColors.brandPrimary)
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
    }
}
