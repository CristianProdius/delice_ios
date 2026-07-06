import SwiftUI
import DesignSystem
import Networking

struct ContinueLearningCard: View {
    let item: EnrolledCourse
    let onResume: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image header — full bleed top
            AsyncImage(url: item.course.imageURL) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                case .empty, .failure:
                    LinearGradient(
                        colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .overlay(
                        Image(systemName: "play.fill")
                            .font(DeliceTypography.displayBold(size: 30))
                            .foregroundStyle(.white.opacity(0.4))
                    )
                @unknown default: DeliceColors.cardSurface
                }
            }
            .aspectRatio(16/9, contentMode: .fill)
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay(alignment: .topLeading) {
                Text(appString(localized: "dashboard.continueEyebrow",
                            defaultValue: "CONTINUE LEARNING"))
                    .font(DeliceTypography.bodySemibold(size: 10))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .tracking(1.5)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Capsule().fill(DeliceColors.background.opacity(0.95)))
                    .padding(DeliceSpacing.md)
            }

            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                Text(item.course.title)
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(2)

                if let desc = item.course.shortDescription {
                    Text(desc)
                        .font(DeliceTypography.body(size: 13))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(2)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("^[\(item.completedLessons) of \(item.totalLessons) lesson](inflect: true)")
                            .font(DeliceTypography.body(size: 12))
                            .foregroundStyle(DeliceColors.mutedFG)
                        Spacer()
                        Text("\(Int(item.progressPercent))%")
                            .font(DeliceTypography.bodySemibold(size: 13))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                    }

                    ProgressView(value: item.progressPercent / 100)
                        .tint(DeliceColors.brandPrimaryText)
                }

                Button(action: onResume) {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                            .font(DeliceTypography.bodySemibold(size: 12))
                            .accessibilityHidden(true)
                        Text(appString(localized: "dashboard.resume", defaultValue: "Resume lesson"))
                    }
                }
                .buttonStyle(DeliceButtonStyle.primary)
                .padding(.top, DeliceSpacing.xs)
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.brandAccent.opacity(0.15), lineWidth: 1)
        )
        .deliceCardShadow()
    }
}
