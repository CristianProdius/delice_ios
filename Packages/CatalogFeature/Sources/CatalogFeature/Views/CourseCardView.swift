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

            // Dark gradient overlay — bottom-heavy
            LinearGradient(
                colors: [
                    Color.black.opacity(0.85),
                    Color.black.opacity(0.55),
                    Color.black.opacity(0.15),
                    Color.clear
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: 340)

            // Top badges row
            VStack {
                HStack(alignment: .top) {
                    HStack(spacing: 6) {
                        Circle().fill(skillColor).frame(width: 6, height: 6)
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
                                    colors: [
                                        Color(red: 0.984, green: 0.749, blue: 0.141),
                                        Color(red: 0.961, green: 0.620, blue: 0.043)
                                    ],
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
                        Label(duration, systemImage: "clock")
                            .font(DeliceTypography.body(size: 11))
                    }
                    Label("\(course.lessonCount) lessons", systemImage: "play.rectangle")
                        .font(DeliceTypography.body(size: 11))

                    Spacer()

                    Text("€\(Int(course.price))")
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
        case .beginner: return Color(red: 0.13, green: 0.65, blue: 0.34)
        case .intermediate: return Color(red: 0.95, green: 0.62, blue: 0.07)
        case .advanced: return Color(red: 0.83, green: 0.18, blue: 0.18)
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
