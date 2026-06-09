import SwiftUI
import DesignSystem

struct ShopHero: View {
    let productCount: Int
    var topInset: CGFloat = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            DeliceColors.brandPrimary
            RadialGradient(
                colors: [DeliceColors.brandAccent.opacity(0.40),
                         DeliceColors.brandAccent.opacity(0.10),
                         Color.clear],
                center: UnitPoint(x: 0.85, y: 0.15),
                startRadius: 0,
                endRadius: 300
            )
            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(DeliceColors.brandAccent)
                        .frame(width: 18, height: 1.5)
                    Text(String(localized: "shop.eyebrow",
                                defaultValue: "DÉLICE SHOP"))
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.brandAccent)
                        .tracking(2.5)
                }
                Text(String(localized: "shop.heroTitle",
                            defaultValue: "Crafted in small batches"))
                    .font(DeliceTypography.displayBold(size: 36))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Text(String(localized: "shop.heroSubtitle",
                            defaultValue: "Single-origin cocoa, slow-conched. Shipped from Moldova."))
                    .font(DeliceTypography.body(size: 14))
                    .italic()
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.bottom, DeliceSpacing.xs)
                if productCount > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 11))
                            .accessibilityHidden(true)
                        Text("^[\(productCount) product](inflect: true)")
                            .font(DeliceTypography.bodySemibold(size: 12))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(.white.opacity(0.12)))
                    .overlay(Capsule().strokeBorder(.white.opacity(0.2), lineWidth: 1))
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, DeliceSpacing.xl)
            .padding(.bottom, DeliceSpacing.xxl)
            .padding(.top, max(topInset + DeliceSpacing.lg, DeliceSpacing.xxl + DeliceSpacing.lg))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 300 + topInset)
        .clipped()
    }
}
