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
            VStack(spacing: 0) {
                AuthBrandHero(
                    tagline: String(localized: "auth.tagline",
                                    defaultValue: "Chocolate & Berries")
                )

                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                        Text(String(localized: "auth.welcomeBackHeading",
                                    defaultValue: "Welcome back"))
                            .font(DeliceTypography.displayBold(size: 28))
                            .foregroundStyle(DeliceColors.brandPrimary)

                        Text(String(localized: "auth.welcomeBackSub",
                                    defaultValue: "Sign in to continue your chocolate journey."))
                            .font(DeliceTypography.body(size: 14))
                            .foregroundStyle(DeliceColors.secondaryFG)
                    }

                    VStack(spacing: DeliceSpacing.md) {
                        AuthFormField(
                            String(localized: "auth.email", defaultValue: "Email"),
                            placeholder: "you@example.com",
                            text: $viewModel.email,
                            kind: .email
                        )

                        AuthFormField(
                            String(localized: "auth.password", defaultValue: "Password"),
                            placeholder: "••••••••",
                            text: $viewModel.password,
                            kind: .password
                        )

                        if let error = viewModel.errorMessage {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(DeliceColors.destructive)
                                    .font(.system(size: 13))
                                Text(error)
                                    .font(DeliceTypography.body(size: 13))
                                    .foregroundStyle(DeliceColors.destructive)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }

                        Button {
                            Task { await viewModel.submitLogin() }
                        } label: {
                            if viewModel.isSubmitting {
                                ProgressView().tint(.white)
                            } else {
                                Text(String(localized: "auth.signIn", defaultValue: "Sign in"))
                            }
                        }
                        .buttonStyle(DeliceButtonStyle.primary)
                        .disabled(viewModel.isSubmitting)
                        .padding(.top, DeliceSpacing.xs)
                    }

                    HStack(spacing: DeliceSpacing.sm) {
                        Rectangle().fill(DeliceColors.foreground.opacity(0.08)).frame(height: 1)
                        Text(String(localized: "auth.or", defaultValue: "or continue with"))
                            .font(DeliceTypography.body(size: 12))
                            .foregroundStyle(DeliceColors.mutedFG)
                            .fixedSize()
                        Rectangle().fill(DeliceColors.foreground.opacity(0.08)).frame(height: 1)
                    }

                    AppleSignInButtonView { payload in
                        await viewModel.submitApple(payload: payload)
                    }

                    AuthPillars()
                        .padding(.top, DeliceSpacing.sm)

                    HStack(spacing: 4) {
                        Spacer()
                        Text(String(localized: "auth.noAccountQ",
                                    defaultValue: "New to Délice?"))
                            .font(DeliceTypography.body(size: 14))
                            .foregroundStyle(DeliceColors.secondaryFG)
                        Button(action: onSignUpTap) {
                            Text(String(localized: "auth.signUp",
                                        defaultValue: "Create account"))
                                .font(DeliceTypography.bodySemibold(size: 14))
                                .foregroundStyle(DeliceColors.brandPrimary)
                        }
                        Spacer()
                    }
                    .padding(.top, DeliceSpacing.xs)
                }
                .padding(.horizontal, DeliceSpacing.lg)
                .padding(.top, DeliceSpacing.xl)
                .padding(.bottom, DeliceSpacing.xxl)
            }
        }
        .background(DeliceColors.background.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .animation(.easeOut(duration: 0.2), value: viewModel.errorMessage)
    }
}
