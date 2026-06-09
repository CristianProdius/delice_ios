import SwiftUI
import DesignSystem
import AppCore

public struct ProfileView: View {
    @Bindable var viewModel: ProfileViewModel
    @State private var confirmSignOut = false

    public init(viewModel: ProfileViewModel) { self.viewModel = viewModel }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                header

                VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                    Text(String(localized: "profile.language", defaultValue: "Language"))
                        .font(DeliceTypography.bodySemibold(size: 14))
                        .foregroundStyle(DeliceColors.secondaryFG)
                    Picker("", selection: $viewModel.selectedLocale) {
                        ForEach(AppLocale.allCases) { l in
                            Text(l.displayName).tag(l)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(DeliceSpacing.lg)
                .background(DeliceColors.cardSurface)
                .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))

                Button(String(localized: "profile.signOut", defaultValue: "Sign out")) {
                    confirmSignOut = true
                }
                .buttonStyle(DeliceButtonStyle.destructive)

                Text(String(localized: "profile.versionNote",
                            defaultValue: "Délice iOS v0.1 — Phase 1 MVP"))
                    .font(DeliceTypography.body(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .frame(maxWidth: .infinity)
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
        .confirmationDialog(
            String(localized: "profile.signOutConfirm", defaultValue: "Sign out of your account?"),
            isPresented: $confirmSignOut, titleVisibility: .visible) {
            Button(String(localized: "profile.signOut", defaultValue: "Sign out"), role: .destructive) {
                Task { await viewModel.signOut() }
            }
            Button(String(localized: "common.cancel", defaultValue: "Cancel"), role: .cancel) {}
        }
    }

    @ViewBuilder
    private var header: some View {
        HStack(spacing: DeliceSpacing.md) {
            Circle()
                .fill(DeliceColors.brandAccent.opacity(0.4))
                .frame(width: 64, height: 64)
                .overlay(
                    Text(initials).font(DeliceTypography.displayBold(size: 24))
                        .foregroundStyle(DeliceColors.brandPrimary)
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(displayName)
                    .font(DeliceTypography.displayBold(size: 20))
                Text(viewModel.user?.email ?? "")
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
            }
            Spacer()
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
    }

    private var displayName: String {
        viewModel.user?.name
            ?? [viewModel.user?.firstName, viewModel.user?.lastName].compactMap { $0 }.joined(separator: " ")
            .nilIfEmpty
            ?? (viewModel.user?.email ?? "")
    }

    private var initials: String {
        let name = displayName
        let parts = name.split(separator: " ").prefix(2)
        return parts.map { String($0.prefix(1)) }.joined().uppercased()
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
