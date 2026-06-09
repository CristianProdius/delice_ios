import SwiftUI
import DesignSystem
import Networking

public struct CourseCardView: View {
    let course: CourseSummary

    public init(course: CourseSummary) { self.course = course }

    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Full-bleed image
            AsyncImage(url: course.imageURL, transaction: Transaction(animation: .easeOut(duration: 0.25))) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .empty, .failure:
                    LinearGradient(
                        colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .overlay(
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.white.opacity(0.18))
                    )
                @unknown default:
                    DeliceColors.brandPrimary
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 340)
            .clipped()

            // Dark gradient overlay — bottom-heavy with explicit stops for WCAG AA contrast
            LinearGradient(
                stops: [
                    .init(color: Color.black.opacity(0.95), location: 0.0),
                    .init(color: Color.black.opacity(0.80), location: 0.35),
                    .init(color: Color.black.opacity(0.30), location: 0.70),
                    .init(color: Color.clear,                location: 1.0)
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: 340)

            // Top badges row
            VStack {
                HStack(alignment: .top) {
                    HStack(spacing: 6) {
                        HStack(spacing: 2) {
                            ForEach(0..<3) { i in
                                Circle()
                                    .fill(i < skillLevelIndex ? skillColor : skillColor.opacity(0.22))
                                    .frame(width: 5, height: 5)
                            }
                        }
                        Text(skillLabel)
                            .font(DeliceTypography.bodySemibold(size: 10))
                            .foregroundStyle(DeliceColors.brandPrimary)
                            .tracking(0.3)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Capsule().fill(.white.opacity(0.95)))

                    Spacer()

                    Text(categoryLabel.uppercased())
                        .font(DeliceTypography.bodySemibold(size: 10))
                        .foregroundStyle(DeliceColors.brandPrimary)
                        .tracking(0.5)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [DeliceColors.amberGradientStart, DeliceColors.amberGradientEnd],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                        )
                }
                Spacer()
            }
            .padding(DeliceSpacing.md)

            // Bottom content over gradient
            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                Rectangle()
                    .fill(DeliceColors.brandAccent)
                    .frame(width: 32, height: 2)

                Text(course.title)
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if let desc = course.shortDescription {
                    Text(desc)
                        .font(DeliceTypography.body(size: 13))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                HStack(spacing: DeliceSpacing.md) {
                    if let duration = course.duration {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .accessibilityHidden(true)
                            Text(duration)
                        }
                        .font(DeliceTypography.body(size: 11))
                    }
                    HStack(spacing: 4) {
                        Image(systemName: "play.rectangle")
                            .accessibilityHidden(true)
                        Text("^[\(course.lessonCount) lesson](inflect: true)")
                    }
                    .font(DeliceTypography.body(size: 11))

                    Spacer()

                    Text(course.price.formatted(.currency(code: "EUR").precision(.fractionLength(0...2))))
                        .font(DeliceTypography.bodySemibold(size: 15))
                        .foregroundStyle(DeliceColors.brandPrimary)
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(Capsule().fill(.white))
                }
                .foregroundStyle(.white.opacity(0.85))
                .padding(.top, 2)
            }
            .padding(DeliceSpacing.lg)
        }
        .frame(height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 8)
    }

    private var skillColor: Color {
        switch course.skillLevel {
        case .beginner:     return DeliceColors.skillLevelBeginner
        case .intermediate: return DeliceColors.skillLevelIntermediate
        case .advanced:     return DeliceColors.skillLevelAdvanced
        }
    }

    private var skillLevelIndex: Int {
        switch course.skillLevel {
        case .beginner:     return 1
        case .intermediate: return 2
        case .advanced:     return 3
        }
    }

    private var skillLabel: String {
        switch course.skillLevel {
        case .beginner: "BEGINNER"
        case .intermediate: "INTERMEDIATE"
        case .advanced: "ADVANCED"
        }
    }

    private var categoryLabel: String {
        switch course.courseType {
        case .course: "Course"
        case .masterclass: "Masterclass"
        case .event: "Event"
        case .workshop: "Workshop"
        }
    }
}
