import SwiftUI
import DesignSystem
import Networking

struct CourseDetailHero: View {
    let course: CourseDetail
    let width: CGFloat?

    init(course: CourseDetail, width: CGFloat? = nil) {
        self.course = course
        self.width = width
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Backdrop image — explicit width pins layout bounds.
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
                                .imageScale(.large)
                                .foregroundStyle(.white.opacity(0.18))
                        )
                    @unknown default:
                        DeliceColors.brandPrimary
                    }
                }
            }
            .frame(width: width, height: 360)
            .clipped()

            LinearGradient(
                stops: [
                    .init(color: DeliceColors.brandPrimary.opacity(0.95), location: 0.0),
                    .init(color: DeliceColors.brandPrimary.opacity(0.75), location: 0.30),
                    .init(color: DeliceColors.brandPrimary.opacity(0.30), location: 0.65),
                    .init(color: Color.black.opacity(0.15),                 location: 1.0)
                ],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(width: width, height: 360)

            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                HStack(spacing: 8) {
                    Rectangle()
                        .fill(DeliceColors.brandAccent)
                        .frame(width: 18, height: 1.5)
                    Text(categoryEyebrow.uppercased())
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .foregroundStyle(DeliceColors.brandAccent)
                        .tracking(2.5)
                }

                Text(course.title)
                    .font(DeliceTypography.displayBold(size: 30))
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                if let short = course.shortDescription {
                    Text(short)
                        .font(DeliceTypography.body(size: 15))
                        .italic()
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, DeliceSpacing.xl)
            .padding(.bottom, DeliceSpacing.xl)
            .frame(width: width, alignment: .leading)
        }
        .frame(width: width, height: 360)
        .clipped()
        .background(
            DeliceColors.brandPrimary
                .ignoresSafeArea(edges: .top)
        )
    }

    private var categoryEyebrow: String {
        switch course.courseType {
        case .course: return appString(localized: "course.eyebrow.course", defaultValue: "COURSE")
        case .masterclass: return appString(localized: "course.eyebrow.masterclass", defaultValue: "MASTERCLASS")
        case .event: return appString(localized: "course.eyebrow.event", defaultValue: "EVENT")
        case .workshop: return appString(localized: "course.eyebrow.workshop", defaultValue: "WORKSHOP")
        }
    }
}
