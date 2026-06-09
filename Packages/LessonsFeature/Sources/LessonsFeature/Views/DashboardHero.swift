import SwiftUI
import DesignSystem

struct DashboardHero: View {
    let firstName: String?
    var topInset: CGFloat = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            DeliceColors.brandPrimary

            // Amber radial glow from upper-right
            RadialGradient(
                colors: [
                    DeliceColors.brandAccent.opacity(0.40),
                    DeliceColors.brandAccent.opacity(0.10),
                    Color.clear
                ],
                center: UnitPoint(x: 0.85, y: 0.15),
                startRadius: 0,
                endRadius: 280
            )

            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(DeliceColors.brandAccent)
                        .frame(width: 18, height: 1.5)
                    Text(String(localized: "dashboard.eyebrow",
                                defaultValue: "MY LEARNING"))
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.brandAccent)
                        .tracking(2.5)
                }

                Text(greeting)
                    .font(DeliceTypography.displayBold(size: 30))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(String(localized: "dashboard.heroSubtitle",
                            defaultValue: "Continue your chocolate journey."))
                    .font(DeliceTypography.body(size: 14))
                    .italic()
                    .foregroundStyle(.white.opacity(0.85))

                Spacer(minLength: 0)
            }
            .padding(.horizontal, DeliceSpacing.xl)
            .padding(.bottom, DeliceSpacing.xl)
            .padding(.top, max(topInset + DeliceSpacing.lg, DeliceSpacing.xxl + DeliceSpacing.lg))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200 + topInset)
        .clipped()
    }

    private var greeting: String {
        if let f = firstName, !f.isEmpty {
            return String(localized: "dashboard.welcomeBackName",
                          defaultValue: "Welcome back, \(f)")
        }
        return String(localized: "dashboard.welcomeBack",
                      defaultValue: "Welcome back")
    }
}

#Preview {
    DashboardHero(firstName: "Maria")
}
