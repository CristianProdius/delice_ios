import SwiftUI
import DesignSystem

struct DashboardStatsRow: View {
    let enrolledCount: Int
    let completedLessons: Int
    let totalLessons: Int
    let overallPercent: Double

    var body: some View {
        HStack(spacing: 0) {
            statChip(
                icon: "graduationcap.fill",
                value: "\(enrolledCount)",
                label: appString(localized: "dashboard.stat.enrolled", defaultValue: "Enrolled")
            )
            divider
            statChip(
                icon: "play.rectangle.fill",
                value: "\(completedLessons)/\(totalLessons)",
                label: appString(localized: "dashboard.stat.lessons", defaultValue: "Lessons")
            )
            divider
            statChip(
                icon: "chart.bar.fill",
                value: "\(Int(overallPercent))%",
                label: appString(localized: "dashboard.stat.progress", defaultValue: "Progress")
            )
        }
        .padding(.vertical, DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }

    private var divider: some View {
        Rectangle()
            .fill(DeliceColors.foreground.opacity(0.08))
            .frame(width: 1, height: 36)
    }

    private func statChip(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(DeliceTypography.bodySemibold(size: 14))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
            Text(value)
                .font(DeliceTypography.displayBold(size: 18))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Text(label)
                .font(DeliceTypography.body(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }
}
