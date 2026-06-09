import SwiftUI
import DesignSystem

struct AuthPillars: View {
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            pillar(
                icon: "sparkles",
                title: String(localized: "auth.pillarPremium",
                              defaultValue: "Premium quality"),
                subtitle: String(localized: "auth.pillarPremiumSub",
                                 defaultValue: "Single-origin cocoa, slow-tempered.")
            )

            Rectangle()
                .fill(DeliceColors.foreground.opacity(0.12))
                .frame(width: 1)
                .padding(.vertical, 6)

            pillar(
                icon: "hands.sparkles.fill",
                title: String(localized: "auth.pillarCraft",
                              defaultValue: "Handcrafted with care"),
                subtitle: String(localized: "auth.pillarCraftSub",
                                 defaultValue: "Small-batch, no shortcuts.")
            )
        }
        .padding(.vertical, DeliceSpacing.md)
        .padding(.horizontal, DeliceSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .fill(DeliceColors.cardSurface.opacity(0.65))
        )
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func pillar(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(DeliceColors.brandAccent)

            Text(title)
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(DeliceColors.brandPrimary)

            Text(subtitle)
                .font(DeliceTypography.body(size: 11))
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    AuthPillars().padding()
}
