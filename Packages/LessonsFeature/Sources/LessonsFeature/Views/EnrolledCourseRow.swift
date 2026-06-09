import SwiftUI
import DesignSystem
import Networking

struct EnrolledCourseRow: View {
    let item: EnrolledCourse

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            AsyncImage(url: item.course.imageURL) { phase in
                if let img = phase.image { img.resizable().scaledToFill() }
                else { Rectangle().fill(DeliceColors.cardSurface) }
            }
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

            VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                Text(item.course.title)
                    .font(DeliceTypography.bodySemibold(size: 15))
                    .foregroundStyle(DeliceColors.foreground)
                    .lineLimit(2)
                Text("\(item.completedLessons)/\(item.totalLessons) lessons")
                    .font(DeliceTypography.body(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
                ProgressView(value: item.progressPercent / 100)
                    .tint(DeliceColors.brandPrimary)
            }

            Spacer()
            ProgressRing(progress: item.progressPercent / 100, size: 40)
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
    }
}
