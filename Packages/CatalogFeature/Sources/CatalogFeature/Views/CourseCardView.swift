import SwiftUI
import DesignSystem
import Networking

public struct CourseCardView: View {
    let course: CourseSummary

    public init(course: CourseSummary) { self.course = course }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                RemoteImage(url: course.imageURL, aspectRatio: 16/9)
                HStack {
                    SkillLevelBadge(level: course.skillLevel)
                    Spacer()
                    Text("€\(Int(course.price))")
                        .font(DeliceTypography.bodySemibold(size: 13))
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(DeliceColors.brandPrimary)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(DeliceSpacing.md)
            }
            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                Text(course.title)
                    .font(DeliceTypography.displayBold(size: 20))
                    .foregroundStyle(DeliceColors.foreground)
                    .lineLimit(2)
                if let desc = course.shortDescription {
                    Text(desc)
                        .font(DeliceTypography.body(size: 14))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(2)
                }
                HStack(spacing: DeliceSpacing.md) {
                    if let duration = course.duration {
                        Label(duration, systemImage: "clock")
                    }
                    Label("\(course.lessonCount) lessons", systemImage: "play.rectangle")
                }
                .font(DeliceTypography.body(size: 12))
                .foregroundStyle(DeliceColors.mutedFG)
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.foreground.opacity(0.08), lineWidth: 1)
        )
        .deliceCardShadow()
    }
}
