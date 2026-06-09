import SwiftUI
import DesignSystem
import AppCore
import Networking

struct ProfileHero: View {
    let user: User?
    var topInset: CGFloat = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            DeliceColors.brandPrimary

            RadialGradient(
                colors: [
                    DeliceColors.brandAccent.opacity(0.40),
                    DeliceColors.brandAccent.opacity(0.10),
                    Color.clear
                ],
                center: UnitPoint(x: 0.85, y: 0.20),
                startRadius: 0,
                endRadius: 280
            )

            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(DeliceColors.brandAccent)
                        .frame(width: 18, height: 1.5)
                    Text(String(localized: "profile.eyebrow",
                                defaultValue: "MY PROFILE"))
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.brandAccent)
                        .tracking(2.5)
                }

                HStack(alignment: .center, spacing: DeliceSpacing.md) {
                    avatar
                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayName)
                            .font(DeliceTypography.displayBold(size: 24))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                        Text(user?.email ?? "")
                            .font(DeliceTypography.body(size: 13))
                            .foregroundStyle(.white.opacity(0.75))
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, DeliceSpacing.xl)
            .padding(.bottom, DeliceSpacing.xl)
            .padding(.top, max(topInset + DeliceSpacing.lg, DeliceSpacing.xxl + DeliceSpacing.lg))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 210 + topInset)
        .clipped()
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(DeliceColors.brandAccent.opacity(0.85))
                .frame(width: 64, height: 64)
            Text(initials)
                .font(DeliceTypography.displayBold(size: 22))
                .foregroundStyle(DeliceColors.brandPrimary)
        }
        .overlay(
            Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1.5)
        )
    }

    private var displayName: String {
        user?.name
            ?? [user?.firstName, user?.lastName].compactMap { $0 }.joined(separator: " ").nilIfEmpty
            ?? (user?.email ?? "—")
    }

    private var initials: String {
        let name = displayName
        let parts = name.split(separator: " ").prefix(2)
        let result = parts.map { String($0.prefix(1)) }.joined().uppercased()
        return result.isEmpty ? "?" : result
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
