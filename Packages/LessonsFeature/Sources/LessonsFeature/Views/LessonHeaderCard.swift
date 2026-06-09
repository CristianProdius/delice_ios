import SwiftUI
import DesignSystem
import Networking

struct LessonHeaderCard: View {
    let lesson: LessonDetail
    let isCompleted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.md) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(DeliceColors.brandAccent)
                    .frame(width: 18, height: 1.5)
                Text(String(localized: "lesson.eyebrow",
                            defaultValue: "LESSON"))
                    .font(DeliceTypography.bodySemibold(size: 11))
                    .foregroundStyle(DeliceColors.brandAccent)
                    .tracking(2.5)

                if isCompleted {
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(.white)
                            .accessibilityHidden(true)
                        Text(String(localized: "lesson.completed",
                                    defaultValue: "Completed"))
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .foregroundStyle(.white)
                            .tracking(0.5)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(
                        Capsule().fill(LinearGradient(
                            colors: [Color(red: 0.13, green: 0.65, blue: 0.34),
                                     Color(red: 0.10, green: 0.55, blue: 0.28)],
                            startPoint: .leading, endPoint: .trailing
                        ))
                    )
                }
            }

            Text(lesson.title)
                .font(DeliceTypography.displayBold(size: 26))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            if let desc = lesson.description, !desc.isEmpty {
                Text(desc)
                    .font(DeliceTypography.body(size: 15))
                    .italic()
                    .foregroundStyle(DeliceColors.secondaryFG)
            }

            HStack(spacing: DeliceSpacing.md) {
                if let secs = lesson.durationSeconds {
                    HStack(spacing: 5) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                            .accessibilityHidden(true)
                        Text(formatDuration(secs))
                            .font(DeliceTypography.body(size: 12))
                            .monospacedDigit()
                    }
                }
                if lesson.quiz?.enabled == true {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 11))
                            .accessibilityHidden(true)
                        Text(String(localized: "lesson.hasQuiz",
                                    defaultValue: "Knowledge check"))
                            .font(DeliceTypography.body(size: 12))
                    }
                }
            }
            .foregroundStyle(DeliceColors.mutedFG)
        }
    }

    private func formatDuration(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return s == 0 ? "\(m)m" : "\(m)m \(s)s"
    }
}
