import SwiftUI
import DesignSystem

/// Full-width hero photograph (sourced from delice.academy) with a legibility scrim and the
/// Délice wordmark anchored near the bottom. Shared across the welcome / login / register
/// surfaces so they all open on the same warm, editorial image.
struct AuthHeroBand: View {
    var height: CGFloat

    var body: some View {
        Group {
            if let hero = DeliceAssets.authHero {
                hero.resizable().scaledToFill()
            } else {
                DeliceColors.brandPrimary
            }
        }
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: .infinity)
        .clipped()
        .overlay(
            LinearGradient(
                colors: [.black.opacity(0.22), .black.opacity(0.02), .black.opacity(0.36)],
                startPoint: .top, endPoint: .bottom
            )
        )
        .overlay(alignment: .bottom) {
            VStack(spacing: 3) {
                Text("DÉLICE")
                    .font(DeliceTypography.display(size: 30))
                    .tracking(4)
                    .foregroundStyle(.white)
                Text(appString(localized: "auth.footerTagline", defaultValue: "Chocolate & Berries"))
                    .font(DeliceTypography.body(size: 13))
                    .italic()
                    .foregroundStyle(.white.opacity(0.92))
            }
            .shadow(color: .black.opacity(0.35), radius: 7, y: 1)
            .padding(.bottom, DeliceSpacing.xxl + DeliceSpacing.sm)   // clear the welcome card's curved overlap
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Délice — Chocolate & Berries"))
    }
}
