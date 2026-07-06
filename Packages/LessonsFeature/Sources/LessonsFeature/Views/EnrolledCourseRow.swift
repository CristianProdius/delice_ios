import SwiftUI
import DesignSystem
import Networking

struct EnrolledCourseRow: View {
    let item: EnrolledCourse

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            AsyncImage(url: item.course.imageURL) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                case .empty, .failure:
                    LinearGradient(
                        colors: [
                            DeliceColors.brandPrimary.opacity(0.55),
                            DeliceColors.brandPrimary
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(DeliceTypography.bodySemibold(size: 18))
                            .foregroundStyle(.white.opacity(0.5))
                    )
                @unknown default:
                    DeliceColors.cardSurface
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

            VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                Text(item.course.title)
                    .font(DeliceTypography.bodySemibold(size: 15))
                    .foregroundStyle(DeliceColors.foreground)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: "play.rectangle")
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .accessibilityHidden(true)
                    Text("\(item.completedLessons)/\(item.totalLessons)")
                        .font(DeliceTypography.body(size: 12))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .monospacedDigit()
                }

                ProgressView(value: item.progressPercent / 100)
                    .tint(DeliceColors.brandPrimaryText)
                    .progressViewStyle(.linear)
            }

            Spacer(minLength: DeliceSpacing.sm)

            ProgressRing(progress: item.progressPercent / 100, size: 40)

            Image(systemName: "chevron.right")
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }
}
