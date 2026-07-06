import SwiftUI
import DesignSystem
import Networking

public struct CourseCardView: View {
    let course: CourseSummary
    let width: CGFloat?

    public init(course: CourseSummary, width: CGFloat? = nil) {
        self.course = course
        self.width = width
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                AsyncImage(url: course.imageURL) { phase in
                    Group {
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .empty, .failure:
                            LinearGradient(
                                colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                            .overlay(
                                Image(systemName: "leaf.fill")
                                    .font(DeliceTypography.displayBold(size: 30))
                                    .foregroundStyle(.white.opacity(0.22))
                            )
                        @unknown default: DeliceColors.cardSurface
                        }
                    }
                }
                .frame(width: imageDimension, height: imageDimension)
                .clipped()

                HStack(alignment: .top) {
                    skillPill
                    Spacer()
                    categoryPill
                }
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(course.title)
                    .font(DeliceTypography.displayBold(size: 14))
                    .foregroundStyle(DeliceColors.foreground)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .truncationMode(.tail)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let desc = course.shortDescription {
                    Text(desc)
                        .font(DeliceTypography.body(size: 11))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(course.price.formatted(.currency(code: "EUR").precision(.fractionLength(0...2))))
                        .font(DeliceTypography.displayBold(size: 16))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                        .monospacedDigit()
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "play.rectangle")
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .accessibilityHidden(true)
                        Text("\(course.lessonCount)")
                            .monospacedDigit()
                    }
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(DeliceColors.mutedFG)
                }
                .padding(.top, 2)
            }
            .padding(DeliceSpacing.md)
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
        .deliceCardShadow()
        .frame(width: width)
    }

    private var imageDimension: CGFloat? {
        // When an explicit width is supplied (from the grid), use it as the square image side.
        // When unset (preview / standalone), fall back to nil so the image sizes to its parent.
        width
    }

    private var skillPill: some View {
        HStack(spacing: 4) {
            HStack(spacing: 2) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(i < skillLevelIndex ? skillColor : skillColor.opacity(0.22))
                        .frame(width: 4, height: 4)
                }
            }
            Text(skillLabel)
                .font(DeliceTypography.bodySemibold(size: 9))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .tracking(0.3)
        }
        .padding(.horizontal, 7).padding(.vertical, 4)
        .background(Capsule().fill(DeliceColors.background.opacity(0.95)))
    }

    private var categoryPill: some View {
        Text(categoryLabel.uppercased())
            .font(DeliceTypography.bodySemibold(size: 9))
            .foregroundStyle(DeliceColors.brandPrimaryText)
            .tracking(0.4)
            .padding(.horizontal, 7).padding(.vertical, 4)
            .background(
                Capsule().fill(DeliceColors.background.opacity(0.95))
            )
            .overlay(
                Capsule().strokeBorder(DeliceColors.brandAccent.opacity(0.55), lineWidth: 1)
            )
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
        case .beginner: return 1
        case .intermediate: return 2
        case .advanced: return 3
        }
    }

    private var skillLabel: String {
        switch course.skillLevel {
        case .beginner: "BEG"
        case .intermediate: "INT"
        case .advanced: "ADV"
        }
    }

    private var categoryLabel: String {
        switch course.courseType {
        case .course: "Course"
        case .masterclass: "Master"
        case .event: "Event"
        case .workshop: "Workshop"
        }
    }
}
