import SwiftUI
import DesignSystem

struct CatalogHero: View {
    let courseCount: Int
    let lessonCount: Int
    var topInset: CGFloat = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            DeliceColors.brandPrimary

            // Amber radial glow from upper-right
            RadialGradient(
                colors: [
                    DeliceColors.brandAccent.opacity(0.45),
                    DeliceColors.brandAccent.opacity(0.12),
                    Color.clear
                ],
                center: UnitPoint(x: 0.85, y: 0.15),
                startRadius: 0,
                endRadius: 340
            )

            // Soft bottom fade
            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.25)],
                startPoint: UnitPoint(x: 0, y: 0.5),
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                // Section label
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(DeliceColors.brandAccent)
                        .frame(width: 18, height: 1.5)
                    Text(String(localized: "catalog.section", defaultValue: "DÉLICE SCHOOL"))
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.brandAccent)
                        .tracking(2.5)
                }

                Text(String(localized: "catalog.heroTitle",
                            defaultValue: "Master the craft"))
                    .font(DeliceTypography.displayBold(size: 38))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(String(localized: "catalog.heroSubtitle",
                            defaultValue: "From bean to bar — pick a course and start learning today."))
                    .font(DeliceTypography.body(size: 14))
                    .italic()
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.bottom, DeliceSpacing.xs)

                if courseCount > 0 {
                    HStack(spacing: DeliceSpacing.md) {
                        HStack(spacing: 6) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 11))
                                .accessibilityHidden(true)
                            Text("^[\(courseCount) course](inflect: true)")
                                .font(DeliceTypography.bodySemibold(size: 12))
                        }
                        Circle().fill(.white.opacity(0.3)).frame(width: 3, height: 3)
                        HStack(spacing: 6) {
                            Image(systemName: "play.rectangle.fill")
                                .font(.system(size: 11))
                                .accessibilityHidden(true)
                            Text("^[\(lessonCount) lesson](inflect: true)")
                                .font(DeliceTypography.bodySemibold(size: 12))
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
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
        .frame(height: 320 + topInset)
        .clipped()
    }
}

#Preview {
    CatalogHero(courseCount: 3, lessonCount: 26)
}
