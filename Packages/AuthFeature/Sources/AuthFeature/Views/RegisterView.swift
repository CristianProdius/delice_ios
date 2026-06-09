import SwiftUI
import DesignSystem

public struct RegisterView: View {
    @Bindable var viewModel: AuthViewModel
    var onBackToLogin: () -> Void

    public init(viewModel: AuthViewModel, onBackToLogin: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onBackToLogin = onBackToLogin
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: DeliceSpacing.xl) {
                AuthBrandHeader(subtitle: String(localized: "auth.joinSubtitle", defaultValue: "Create your account to enroll in courses."))
                    .padding(.top, DeliceSpacing.xxl)

                VStack(spacing: DeliceSpacing.md) {
                    HStack {
                        TextField("First name", text: $viewModel.firstName)
                            #if os(iOS)
                            .textContentType(.givenName)
                            #endif
                            .padding(DeliceSpacing.md)
                            .background(DeliceColors.cardSurface)
                            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
                        TextField("Last name", text: $viewModel.lastName)
                            #if os(iOS)
                            .textContentType(.familyName)
                            #endif
                            .padding(DeliceSpacing.md)
                            .background(DeliceColors.cardSurface)
                            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
                    }

                    TextField("Email", text: $viewModel.email)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        #endif
                        .padding(DeliceSpacing.md)
                        .background(DeliceColors.cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

                    SecureField("Password", text: $viewModel.password)
                        #if os(iOS)
                        .textContentType(.newPassword)
                        #endif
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
                        Task { await viewModel.submitRegister() }
                    } label: {
                        if viewModel.isSubmitting { ProgressView().tint(.white) }
                        else { Text(String(localized: "auth.createAccount", defaultValue: "Create account")) }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(viewModel.isSubmitting)
                }

                AppleSignInButtonView { payload in
                    await viewModel.submitApple(payload: payload)
                }

                Button(action: onBackToLogin) {
                    Text(String(localized: "auth.haveAccountCTA", defaultValue: "Already have an account? Sign in"))
                        .font(DeliceTypography.bodyMedium(size: 14))
                        .foregroundStyle(DeliceColors.brandPrimary)
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
    }
}
