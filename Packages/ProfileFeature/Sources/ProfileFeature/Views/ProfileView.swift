import SwiftUI
import DesignSystem
import AppCore
#if canImport(UIKit)
import UIKit
#endif

public struct ProfileView: View {
    @Bindable var viewModel: ProfileViewModel
    @State private var confirmSignOut = false
    @State private var showFeedbackPlaceholder = false

    public init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                PageHeader(
                    title: headerTitle,
                    subtitle: headerSubtitle,
                    avatarInitials: viewModel.user?.initials,
                    avatarImageURL: viewModel.user?.imageURL
                )
                .padding(.top, DeliceSpacing.md)

                VStack(spacing: DeliceSpacing.lg) {
                    membershipCard

                    ProfileSettingsGroup(
                        title: appString(localized: "profile.section.preferences",
                                      defaultValue: "Preferences")
                    ) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: DeliceSpacing.md) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: DeliceRadius.md)
                                        .fill(DeliceColors.brandAccent.opacity(0.18))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "globe")
                                        .font(DeliceTypography.bodyMedium(size: 14))
                                        .foregroundStyle(DeliceColors.brandPrimaryText)
                                        .accessibilityHidden(true)
                                }
                                Text(appString(localized: "profile.language",
                                            defaultValue: "Language"))
                                    .font(DeliceTypography.bodyMedium(size: 15))
                                    .foregroundStyle(DeliceColors.foreground)
                                Spacer()
                            }
                            .padding(.top, 10).padding(.horizontal, DeliceSpacing.md)

                            Picker("", selection: $viewModel.selectedLocale) {
                                ForEach(AppLocale.allCases) { l in
                                    Text(l.displayName).tag(l)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, DeliceSpacing.md)

                            Divider().padding(.leading, DeliceSpacing.xxl + DeliceSpacing.xs)

                            HStack(spacing: DeliceSpacing.md) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: DeliceRadius.md)
                                        .fill(DeliceColors.brandAccent.opacity(0.18))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: appearanceIcon)
                                        .font(DeliceTypography.bodyMedium(size: 14))
                                        .foregroundStyle(DeliceColors.brandPrimaryText)
                                        .accessibilityHidden(true)
                                }
                                Text(appString(localized: "profile.theme",
                                            defaultValue: "Theme"))
                                    .font(DeliceTypography.bodyMedium(size: 15))
                                    .foregroundStyle(DeliceColors.foreground)
                                Spacer()
                            }
                            .padding(.top, 6).padding(.horizontal, DeliceSpacing.md)

                            Picker("", selection: $viewModel.selectedAppearance) {
                                ForEach(AppAppearance.allCases) { a in
                                    Text(a.displayName).tag(a)
                                }
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, DeliceSpacing.md)
                            .padding(.bottom, DeliceSpacing.md)
                        }
                    }

                    ProfileSettingsGroup(
                        title: appString(localized: "profile.section.about",
                                      defaultValue: "About")
                    ) {
                        ProfileSettingsRow(
                            icon: "info.circle.fill",
                            title: appString(localized: "profile.version",
                                          defaultValue: "App version"),
                            value: appVersion
                        )
                        Divider().padding(.leading, DeliceSpacing.xxl + DeliceSpacing.xs)
                        ProfileSettingsRow(
                            icon: "envelope.fill",
                            title: appString(localized: "profile.feedback",
                                          defaultValue: "Send feedback"),
                            action: { openFeedback() }
                        )
                        Divider().padding(.leading, DeliceSpacing.xxl + DeliceSpacing.xs)
                        ProfileSettingsRow(
                            icon: "lock.shield.fill",
                            title: appString(localized: "profile.privacy",
                                          defaultValue: "Privacy policy"),
                            action: { openURL("https://delice.academy/privacy") }
                        )
                        Divider().padding(.leading, DeliceSpacing.xxl + DeliceSpacing.xs)
                        ProfileSettingsRow(
                            icon: "doc.text.fill",
                            title: appString(localized: "profile.terms",
                                          defaultValue: "Terms of service"),
                            action: { openURL("https://delice.academy/terms") }
                        )
                    }

                    Button(appString(localized: "profile.signOut",
                                  defaultValue: "Sign out")) {
                        confirmSignOut = true
                    }
                    .buttonStyle(DeliceButtonStyle.destructive)

                    footer
                        .padding(.top, DeliceSpacing.md)
                }
            }
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.bottom, DeliceSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(DeliceColors.background.ignoresSafeArea())
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .confirmationDialog(
            appString(localized: "profile.signOutConfirm",
                   defaultValue: "Sign out of your account?"),
            isPresented: $confirmSignOut, titleVisibility: .visible
        ) {
            Button(appString(localized: "profile.signOut", defaultValue: "Sign out"),
                   role: .destructive) {
                Task { await viewModel.signOut() }
            }
            Button(appString(localized: "common.cancel", defaultValue: "Cancel"),
                   role: .cancel) {}
        }
        .alert(
            appString(localized: "profile.feedback", defaultValue: "Send feedback"),
            isPresented: $showFeedbackPlaceholder
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(appString(localized: "profile.feedbackMessage",
                        defaultValue: "Email us at hello@delice.academy"))
        }
    }

    private var membershipCard: some View {
        HStack(spacing: DeliceSpacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(appString(localized: "profile.role",
                            defaultValue: "Role"))
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .tracking(0.5)
                Text((viewModel.user?.role ?? "student").capitalized)
                    .font(DeliceTypography.bodySemibold(size: 15))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
            }
            Spacer()
            Image(systemName: "graduationcap.fill")
                .font(DeliceTypography.displayBold(size: 24))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
        )
    }

    private var footer: some View {
        VStack(spacing: 6) {
            DeliceLogo(height: 36)
            Text(appString(localized: "profile.versionNote",
                        defaultValue: "Délice iOS v0.1 — Phase 1 MVP"))
                .font(DeliceTypography.body(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
        }
        .frame(maxWidth: .infinity)
    }

    private var appearanceIcon: String {
        switch viewModel.selectedAppearance {
        case .light:  "sun.max.fill"
        case .dark:   "moon.fill"
        case .system: "circle.lefthalf.filled"
        }
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    private var headerTitle: String {
        let first = viewModel.user?.firstName?.trimmingCharacters(in: .whitespaces) ?? ""
        if !first.isEmpty { return first }
        return appString(localized: "tab.profile", defaultValue: "Profile")
    }

    private var headerSubtitle: String {
        if let email = viewModel.user?.email, !email.isEmpty { return email }
        return appString(localized: "profile.headerSubtitleFallback",
                      defaultValue: "Your account")
    }

    private func openFeedback() {
        #if canImport(UIKit)
        if let url = URL(string: "mailto:hello@delice.academy?subject=Délice%20iOS%20feedback"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            showFeedbackPlaceholder = true
        }
        #else
        showFeedbackPlaceholder = true
        #endif
    }

    private func openURL(_ s: String) {
        #if canImport(UIKit)
        guard let url = URL(string: s) else { return }
        UIApplication.shared.open(url)
        #endif
    }
}
