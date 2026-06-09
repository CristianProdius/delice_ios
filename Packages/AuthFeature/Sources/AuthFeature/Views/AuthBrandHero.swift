import SwiftUI
import DesignSystem

struct AuthBrandHero: View {
    let tagline: String

    var body: some View {
        ZStack {
            // Warm brown base — brand primary
            DeliceColors.brandPrimary

            // Radial amber glow (cocoa pod warmth)
            RadialGradient(
                colors: [
                    DeliceColors.brandAccent.opacity(0.45),
                    DeliceColors.brandAccent.opacity(0.18),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 220
            )

            // Subtle vignette toward edges
            RadialGradient(
                colors: [Color.clear, Color.black.opacity(0.25)],
                center: .center,
                startRadius: 180,
                endRadius: 420
            )

            VStack(spacing: DeliceSpacing.md) {
                Spacer()

                // Wordmark
                Text("DÉLICE")
                    .font(DeliceTypography.display(size: 44))
                    .tracking(8)
                    .foregroundStyle(Color.white)

                // Amber accent line
                LinearGradient(
                    colors: [
                        Color.clear,
                        DeliceColors.brandAccent.opacity(0.85),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 90, height: 1)

                // Tagline
                Text(tagline)
                    .font(DeliceTypography.display(size: 14))
                    .italic()
                    .foregroundStyle(DeliceColors.brandAccent.opacity(0.95))
                    .tracking(2)

                Spacer()
            }
            .padding(.bottom, DeliceSpacing.lg)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .clipped()
    }
}

#Preview {
    AuthBrandHero(tagline: "Chocolate & Berries")
}
