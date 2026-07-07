import SwiftUI
import DesignSystem

public struct RegisterView: View {
    @Bindable var viewModel: AuthViewModel
    var onBack: () -> Void
    var onBackToLogin: () -> Void

    @State private var showOAuthPlaceholder = false

    public init(viewModel: AuthViewModel,
                onBack: @escaping () -> Void,
                onBackToLogin: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onBack = onBack
        self.onBackToLogin = onBackToLogin
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            GeometryReader { geo in
                ScrollView {
                    VStack(spacing: 0) {
                        AuthHeroBand(height: max(190, geo.size.height * 0.22))

                        VStack(spacing: DeliceSpacing.lg) {
                            headline

                            Group {
                                if viewModel.isGoogleSignInAvailable {
                                    ViewThatFits(in: .horizontal) {
                                        HStack(spacing: DeliceSpacing.md) {
                                            GoogleSignInButton(variant: .compact) { handleGoogleTap() }
                                            appleButton
                                        }
                                        VStack(spacing: DeliceSpacing.md) {
                                            GoogleSignInButton(variant: .full) { handleGoogleTap() }
                                            appleButton
                                        }
                                    }
                                } else {
                                    appleButton
                                }
                            }

                            orDivider

                            VStack(spacing: DeliceSpacing.md) {
                                HStack(spacing: DeliceSpacing.md) {
                                    AuthFormField(
                                        appString(localized: "auth.firstName", defaultValue: "First name"),
                                        placeholder: "Maria",
                                        text: $viewModel.firstName,
                                        kind: .firstName
                                    )
                                    AuthFormField(
                                        appString(localized: "auth.lastName", defaultValue: "Last name"),
                                        placeholder: "Iancu",
                                        text: $viewModel.lastName,
                                        kind: .lastName
                                    )
                                }

                                AuthFormField(
                                    appString(localized: "auth.emailLabel", defaultValue: "Email Address"),
                                    placeholder: "you@example.com",
                                    text: $viewModel.email,
                                    kind: .email
                                )

                                AuthFormField(
                                    appString(localized: "auth.password", defaultValue: "Password"),
                                    placeholder: "At least 8 characters",
                                    text: $viewModel.password,
                                    kind: .newPassword
                                )

                                if let error = viewModel.errorMessage {
                                    errorRow(error)
                                }
                            }

                            Button {
                                Task { await viewModel.submitRegister() }
                            } label: {
                                if viewModel.isSubmitting {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(appString(localized: "auth.createAccount", defaultValue: "Create account"))
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .buttonStyle(DeliceButtonStyle.primary)
                            .disabled(viewModel.isSubmitting)
                            .padding(.top, DeliceSpacing.sm)

                            loginSwitch
                                .padding(.top, DeliceSpacing.xs)
                        }
                        .padding(.horizontal, DeliceSpacing.lg)
                        .padding(.vertical, DeliceSpacing.xl)
                        .frame(maxWidth: .infinity)
                        .background(
                            DeliceColors.background
                                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
                        )
                        .padding(.top, -28)
                    }
                    .frame(minHeight: geo.size.height)
                }
                .ignoresSafeArea(edges: .top)
                .scrollDismissesKeyboard(.interactively)
            }

            backButton
        }
        .background(DeliceColors.background.ignoresSafeArea())
        .animation(DeliceMotion.standard, value: viewModel.errorMessage)
        .alert(
            appString(localized: "auth.comingSoonTitle", defaultValue: "Coming soon"),
            isPresented: $showOAuthPlaceholder
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(appString(localized: "auth.googleComingSoon",
                        defaultValue: "Sign in with Google will be available once our team finishes the backend integration."))
        }
    }

    // MARK: - Pieces

    private var backButton: some View {
        Button(action: onBack) {
            Image(systemName: "chevron.left")
                .font(DeliceTypography.bodySemibold(size: 16))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(Circle().fill(.black.opacity(0.30)))
        }
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
        .accessibilityLabel(Text(appString(localized: "common.back", defaultValue: "Back")))
        .padding(.leading, DeliceSpacing.sm)
        .padding(.top, DeliceSpacing.xs)
    }

    private var headline: some View {
        VStack(spacing: DeliceSpacing.sm) {
            Text(appString(localized: "auth.registerHeading", defaultValue: "Create your account"))
                .font(DeliceTypography.displayBold(size: 28))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .multilineTextAlignment(.center)

            Text(appString(localized: "auth.registerSubheading",
                        defaultValue: "Join Délice to enroll in courses and order chocolate."))
                .font(DeliceTypography.body(size: 14))
                .foregroundStyle(DeliceColors.mutedFG)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DeliceSpacing.md)
        }
    }

    @ViewBuilder
    private var appleButton: some View {
        AppleSignInButtonView(
            onAuthorized: { payload in await viewModel.submitApple(payload: payload) },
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

    private func errorRow(_ error: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(DeliceColors.destructive)
                .font(DeliceTypography.bodySemibold(size: 13))
                .accessibilityHidden(true)
            Text(error)
                .font(DeliceTypography.body(size: 13))
                .foregroundStyle(DeliceColors.destructive)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity)
    }

    private var orDivider: some View {
        HStack(spacing: DeliceSpacing.sm) {
            Rectangle().fill(DeliceColors.foreground.opacity(0.10)).frame(height: 1)
            Text(appString(localized: "auth.orContinueWith", defaultValue: "Or continue with"))
                .font(DeliceTypography.body(size: 12))
                .foregroundStyle(DeliceColors.mutedFG)
                .fixedSize()
            Rectangle().fill(DeliceColors.foreground.opacity(0.10)).frame(height: 1)
        }
    }

    private var loginSwitch: some View {
        HStack(spacing: 4) {
            Text(appString(localized: "auth.haveAccountQ", defaultValue: "Already have an account?"))
                .font(DeliceTypography.body(size: 13))
                .foregroundStyle(DeliceColors.secondaryFG)
            Button(action: onBackToLogin) {
                Text(appString(localized: "auth.login", defaultValue: "Login"))
                    .font(DeliceTypography.bodySemibold(size: 13))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
