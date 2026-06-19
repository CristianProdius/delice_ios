import SwiftUI
import DesignSystem
import Networking

public struct CourseDetailView: View {
    @Bindable var viewModel: CourseDetailViewModel
    public var onLessonSelected: (String, String) -> Void

    public init(viewModel: CourseDetailViewModel, onLessonSelected: @escaping (String, String) -> Void) {
        self.viewModel = viewModel
        self.onLessonSelected = onLessonSelected
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            VStack(spacing: 0) {
                ScrollView {
                    if let course = viewModel.course {
                        VStack(spacing: 0) {
                            CourseDetailHero(course: course, width: width)

                            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                                metadataRow(course: course)

                                if !course.whatYouWillLearn.isEmpty {
                                    whatYoullLearn(course.whatYouWillLearn)
                                }

                                if let desc = course.description, !desc.isEmpty {
                                    descriptionBlock(desc)
                                }

                                curriculumHeader(course: course)

                                ChapterAccordionView(
                                    chapters: course.chapters,
                                    isEnrolled: course.isEnrolled
                                ) { _, lesson in
                                    onLessonSelected(course.id, lesson.id)
                                }
                            }
                            .padding(DeliceSpacing.lg)
                            .frame(width: width, alignment: .leading)
                        }
                        .frame(width: width)
                    } else if viewModel.isLoading {
                        loadingPlaceholder
                            .padding(.top, DeliceSpacing.xxl)
                            .padding(DeliceSpacing.lg)
                            .frame(width: width)
                    } else if let err = viewModel.errorMessage {
                        errorState(err)
                            .padding(.top, DeliceSpacing.xxl)
                            .padding(DeliceSpacing.lg)
                            .frame(width: width)
                    }
                }

                if Self.isCourseEnrollmentAvailable, let course = viewModel.course, !course.isEnrolled {
                    stickyEnrollBar(price: course.price)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            #endif
            .task { await viewModel.load() }
        }
    }

    // MARK: - Sticky enroll bar

    /// The paid "Enroll" CTA is hidden until course purchase is wired to StoreKit IAP
    /// (the `// Phase 2 — StoreKit IAP` button below). Showing a priced CTA that does
    /// nothing on tap is an App Review rejection (non-functional feature, Guideline 2.1),
    /// and digital course access must go through IAP — never an external/web checkout.
    /// Flip to `true` once the in-app purchase + entitlement flow is implemented.
    static let isCourseEnrollmentAvailable = false

    @ViewBuilder
    private func stickyEnrollBar(price: Double) -> some View {
        VStack(spacing: 0) {
            Divider().opacity(0.4)
            HStack(spacing: DeliceSpacing.md) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(localized: "course.priceLabel", defaultValue: "Lifetime access"))
                        .font(DeliceTypography.body(size: 10))
                        .tracking(1.5)
                        .foregroundStyle(DeliceColors.mutedFG)
                    Text(price.formatted(.currency(code: "EUR").precision(.fractionLength(0...2))))
                        .font(DeliceTypography.displayBold(size: 20))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                        .monospacedDigit()
                }

                Spacer(minLength: DeliceSpacing.md)

                Button {
                    // Phase 2 — StoreKit IAP
                } label: {
                    Text(String(localized: "course.enrollCTA.short",
                                defaultValue: "Enroll"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(DeliceButtonStyle.primary)
                .frame(minWidth: 160)
            }
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.vertical, DeliceSpacing.md)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Subviews

    @ViewBuilder
    private func metadataRow(course: CourseDetail) -> some View {
        HStack(spacing: DeliceSpacing.md) {
            skillPill(course.skillLevel)
            if let d = course.duration {
                metaPill(icon: "clock", label: d)
            }
            metaPill(icon: "play.rectangle",
                     label: String(format: NSLocalizedString("course.lessonsCount",
                                                              value: "%d lessons",
                                                              comment: ""),
                                   course.chapters.flatMap(\.lessons).count))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func skillPill(_ level: SkillLevel) -> some View {
        let (color, label, idx): (Color, String, Int) = {
            switch level {
            case .beginner:     return (DeliceColors.skillLevelBeginner, "Beginner", 1)
            case .intermediate: return (DeliceColors.skillLevelIntermediate, "Intermediate", 2)
            case .advanced:     return (DeliceColors.skillLevelAdvanced, "Advanced", 3)
            }
        }()
        return HStack(spacing: 6) {
            HStack(spacing: 2) {
                ForEach(0..<3) { i in
                    Circle().fill(i < idx ? color : color.opacity(0.22)).frame(width: 5, height: 5)
                }
            }
            Text(label.uppercased())
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .tracking(0.5)
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(Capsule().fill(DeliceColors.cardSurface))
        .overlay(Capsule().strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1))
    }

    private func metaPill(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .accessibilityHidden(true)
            Text(label)
                .font(DeliceTypography.bodySemibold(size: 11))
        }
        .foregroundStyle(DeliceColors.brandPrimaryText)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(Capsule().fill(DeliceColors.cardSurface))
        .overlay(Capsule().strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1))
    }

    @ViewBuilder
    private func whatYoullLearn(_ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            sectionEyebrow(
                String(localized: "course.whatYoullLearnEyebrow",
                       defaultValue: "WHAT YOU'LL LEARN")
            )
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: DeliceSpacing.sm) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(DeliceColors.brandAccent)
                        .font(.system(size: 14))
                        .accessibilityHidden(true)
                    Text(item)
                        .font(DeliceTypography.body(size: 15))
                        .foregroundStyle(DeliceColors.foreground)
                }
            }
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.brandAccent.opacity(0.15), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func descriptionBlock(_ desc: String) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            sectionEyebrow(
                String(localized: "course.aboutEyebrow",
                       defaultValue: "ABOUT THIS COURSE")
            )
            Text(desc)
                .font(DeliceTypography.body(size: 15))
                .foregroundStyle(DeliceColors.foreground)
                .multilineTextAlignment(.leading)
        }
    }

    @ViewBuilder
    private func curriculumHeader(course: CourseDetail) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            sectionEyebrow(
                String(localized: "course.curriculumEyebrow",
                       defaultValue: "CURRICULUM")
            )
            HStack {
                Text(String(localized: "course.curriculum",
                            defaultValue: "Curriculum"))
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                Spacer()
                Text("^[\(course.chapters.count) chapter](inflect: true)")
                    .font(DeliceTypography.bodySemibold(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
            }
        }
    }

    @ViewBuilder
    private func sectionEyebrow(_ text: String) -> some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(DeliceColors.brandAccent)
                .frame(width: 18, height: 1.5)
            Text(text)
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2.5)
        }
    }

    @ViewBuilder
    private var loadingPlaceholder: some View {
        VStack(spacing: DeliceSpacing.lg) {
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .fill(DeliceColors.cardSurface)
                .aspectRatio(16/9, contentMode: .fit)
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(height: 26)
                    .padding(.trailing, 80)
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: 14)
                    .padding(.trailing, 120)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func errorState(_ err: String) -> some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 32))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(err)
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(String(localized: "common.retry", defaultValue: "Retry")) {
                Task { await viewModel.load() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
