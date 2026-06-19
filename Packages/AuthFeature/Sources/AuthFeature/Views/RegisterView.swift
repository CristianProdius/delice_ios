import SwiftUI
import DesignSystem

public struct RegisterView: View {
    @Bindable var viewModel: AuthViewModel
    var onBackToLogin: () -> Void

    @State private var showOAuthPlaceholder = false

    public init(viewModel: AuthViewModel, onBackToLogin: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onBackToLogin = onBackToLogin
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, DeliceSpacing.lg)
                    .padding(.top, DeliceSpacing.md)

                VStack(spacing: DeliceSpacing.lg) {
                    headline
                        .padding(.top, DeliceSpacing.xxl)

                    Group {
                        if viewModel.isGoogleSignInAvailable {
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 12) {
                                    GoogleSignInButton(variant: .compact) { handleGoogleTap() }
                                    appleButton
                                }
                                VStack(spacing: 12) {
                                    GoogleSignInButton(variant: .full) { handleGoogleTap() }
                                    appleButton
                                }
                            }
                        } else {
                            appleButton
                        }
                    }
                    .padding(.top, DeliceSpacing.lg)

                    orDivider

                    VStack(spacing: DeliceSpacing.md) {
                        HStack(spacing: DeliceSpacing.md) {
                            AuthFormField(
                                String(localized: "auth.firstName", defaultValue: "First name"),
                                placeholder: "Maria",
                                text: $viewModel.firstName,
                                kind: .firstName
                            )
                            AuthFormField(
                                String(localized: "auth.lastName", defaultValue: "Last name"),
                                placeholder: "Iancu",
                                text: $viewModel.lastName,
                                kind: .lastName
                            )
                        }

                        AuthFormField(
                            String(localized: "auth.emailLabel",
                                   defaultValue: "Email Address"),
                            placeholder: "you@example.com",
                            text: $viewModel.email,
                            kind: .email
                        )

                        AuthFormField(
                            String(localized: "auth.password", defaultValue: "Password"),
                            placeholder: "At least 8 characters",
                            text: $viewModel.password,
                            kind: .newPassword
                        )

                        if let error = viewModel.errorMessage {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(DeliceColors.destructive)
                                    .font(.system(size: 13))
                                    .accessibilityHidden(true)
                                Text(error)
                                    .font(DeliceTypography.body(size: 13))
                                    .foregroundStyle(DeliceColors.destructive)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }
                    }

                    Button {
                        Task { await viewModel.submitRegister() }
                    } label: {
                        if viewModel.isSubmitting {
                            ProgressView().tint(.white)
                        } else {
                            Text(String(localized: "auth.createAccount",
                                        defaultValue: "Create account"))
                        }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(viewModel.isSubmitting)
                    .padding(.top, DeliceSpacing.sm)
                }
                .padding(.horizontal, DeliceSpacing.lg)
                .padding(.bottom, DeliceSpacing.xxl)

                Spacer(minLength: DeliceSpacing.xxl)

                footer
                    .padding(.bottom, DeliceSpacing.lg)
            }
        }
        .background(DeliceColors.background.ignoresSafeArea())
        .scrollDismissesKeyboard(.interactively)
        .animation(.easeOut(duration: 0.2), value: viewModel.errorMessage)
        .alert(
            String(localized: "auth.comingSoonTitle", defaultValue: "Coming soon"),
            isPresented: $showOAuthPlaceholder
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(String(localized: "auth.googleComingSoon",
                        defaultValue: "Sign in with Google will be available once our team finishes the backend integration."))
        }
    }

    @ViewBuilder
    private var appleButton: some View {
        AppleSignInButtonView(
            onAuthorized: { payload in
                await viewModel.submitApple(payload: payload)
            },
            onError: { viewModel.errorMessage = $0 }
        )
        .frame(maxWidth: .infinity)
    }

    private func handleGoogleTap() {
        if viewModel.isGoogleConfigured {
            Task { await viewModel.submitGoogle() }
        } else {
            showOAuthPlaceholder = true
        }
    }

    private var topBar: some View {
        HStack(spacing: 4) {
            Spacer()
            Text(String(localized: "auth.haveAccountQ",
                        defaultValue: "Already have an account?"))
                .font(DeliceTypography.body(size: 13))
                .foregroundStyle(DeliceColors.secondaryFG)
            Button(action: onBackToLogin) {
                Text(String(localized: "auth.login", defaultValue: "Login"))
                    .font(DeliceTypography.bodySemibold(size: 13))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
            }
        }
    }

    private var headline: some View {
        VStack(spacing: DeliceSpacing.sm) {
            DeliceLogo(height: 80)

            Text(String(localized: "auth.registerHeading",
                        defaultValue: "Create your account"))
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.foreground)
                .multilineTextAlignment(.center)
                .padding(.top, DeliceSpacing.sm)

            Text(String(localized: "auth.registerSubheading",
                        defaultValue: "Join Délice to enroll in courses and order chocolate."))
                .font(DeliceTypography.body(size: 14))
                .foregroundStyle(DeliceColors.mutedFG)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DeliceSpacing.md)
        }
    }

    private var orDivider: some View {
        HStack(spacing: DeliceSpacing.sm) {
            Rectangle().fill(DeliceColors.foreground.opacity(0.10)).frame(height: 1)
            Text(String(localized: "auth.orContinueWith",
                        defaultValue: "Or continue with"))
                .font(DeliceTypography.body(size: 12))
                .foregroundStyle(DeliceColors.mutedFG)
                .fixedSize()
            Rectangle().fill(DeliceColors.foreground.opacity(0.10)).frame(height: 1)
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text(String(localized: "auth.footerBrand", defaultValue: "Délice"))
                .font(DeliceTypography.display(size: 14))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .tracking(2)
            Text(String(localized: "auth.footerTagline",
                        defaultValue: "Chocolate & Berries"))
                .font(DeliceTypography.body(size: 11))
                .italic()
                .foregroundStyle(DeliceColors.mutedFG)
        }
    }
}
