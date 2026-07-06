import SwiftUI
import DesignSystem

public struct AIAssistantCard: View {
    public var onTap: () -> Void

    public init(onTap: @escaping () -> Void) {
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topLeading) {
                // Background with subtle gradient
                RoundedRectangle(cornerRadius: DeliceRadius.xl)
                    .fill(
                        LinearGradient(
                            colors: [
                                DeliceColors.cardSurface,
                                DeliceColors.brandAccent.opacity(0.18)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: DeliceRadius.xl)
                            .strokeBorder(DeliceColors.brandAccent.opacity(0.25), lineWidth: 1)
                    )

                // Decorative sparkles
                Image(systemName: "sparkle")
                    .font(DeliceTypography.bodySemibold(size: 18))
                    .foregroundStyle(DeliceColors.brandAccent.opacity(0.35))
                    .rotationEffect(.degrees(-12))
                    .offset(x: 24, y: 20)
                    .accessibilityHidden(true)
                Image(systemName: "sparkle")
                    .font(DeliceTypography.bodySemibold(size: 11))
                    .foregroundStyle(DeliceColors.brandAccent.opacity(0.45))
                    .offset(x: 56, y: 38)
                    .accessibilityHidden(true)

                // Large hero sparkle on the right
                Image(systemName: "sparkles")
                    .font(DeliceTypography.displayBold(size: 30))
                    .imageScale(.large)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                DeliceColors.amberGradientStart.opacity(0.6),
                                DeliceColors.amberGradientEnd.opacity(0.4)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, DeliceSpacing.lg)
                    .padding(.top, DeliceSpacing.md)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkle")
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .foregroundStyle(DeliceColors.brandAccent)
                            .accessibilityHidden(true)
                        Text(appString(localized: "ai.eyebrow",
                                    defaultValue: "DÉLICE AI"))
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .foregroundStyle(DeliceColors.brandAccent)
                            .tracking(2)
                    }

                    Text(appString(localized: "ai.cardTitle",
                                defaultValue: "Your chocolate companion"))
                        .font(DeliceTypography.displayBold(size: 22))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(appString(localized: "ai.cardDescription",
                                defaultValue: "Ask about recipes, tempering tips, origin notes, or translate tasting notes into any language."))
                        .font(DeliceTypography.body(size: 13))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 6) {
                        Image(systemName: "wand.and.stars")
                            .font(DeliceTypography.bodySemibold(size: 12))
                            .accessibilityHidden(true)
                        Text(appString(localized: "ai.askNow", defaultValue: "Ask now"))
                            .font(DeliceTypography.bodySemibold(size: 13))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(DeliceColors.brandPrimary))
                    .padding(.top, DeliceSpacing.xs)
                }
                .padding(DeliceSpacing.lg)
            }
        }
        .buttonStyle(.plain)
        .deliceCardShadow()
        .accessibilityElement(children: .combine)
    }
}
