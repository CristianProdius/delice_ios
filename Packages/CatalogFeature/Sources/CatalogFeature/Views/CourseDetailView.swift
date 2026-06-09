import SwiftUI
import DesignSystem
import Networking

public struct CourseDetailView: View {
    @Bindable var viewModel: CourseDetailViewModel
    public var onLessonSelected: (String, String) -> Void   // (courseId, lessonId)

    public init(viewModel: CourseDetailViewModel, onLessonSelected: @escaping (String, String) -> Void) {
        self.viewModel = viewModel
        self.onLessonSelected = onLessonSelected
    }

    public var body: some View {
        ScrollView {
            if let course = viewModel.course {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    RemoteImage(url: course.imageURL, aspectRatio: 16/9)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))

                    Text(course.title)
                        .font(DeliceTypography.displayBold(size: 28))
                        .foregroundStyle(DeliceColors.brandPrimaryText)

                    if let short = course.shortDescription {
                        Text(short).font(DeliceTypography.body(size: 16))
                            .foregroundStyle(DeliceColors.secondaryFG)
                    }

                    HStack(spacing: DeliceSpacing.md) {
                        SkillLevelBadge(level: course.skillLevel)
                        if let d = course.duration {
                            Label(d, systemImage: "clock")
                                .font(DeliceTypography.body(size: 13))
                                .foregroundStyle(DeliceColors.mutedFG)
                        }
                        Label("\(course.chapters.flatMap(\.lessons).count) lessons", systemImage: "play.rectangle")
                            .font(DeliceTypography.body(size: 13))
                            .foregroundStyle(DeliceColors.mutedFG)
                    }

                    if !course.whatYouWillLearn.isEmpty {
                        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                            Text(String(localized: "course.whatYoullLearn", defaultValue: "What you'll learn"))
                                .font(DeliceTypography.displayBold(size: 18))
                            ForEach(course.whatYouWillLearn, id: \.self) { item in
                                HStack(alignment: .top, spacing: DeliceSpacing.sm) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(DeliceColors.brandAccent)
                                    Text(item).font(DeliceTypography.body(size: 15))
                                }
                            }
                        }
                        .padding(DeliceSpacing.lg)
                        .background(DeliceColors.cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
                    }

                    if let desc = course.description {
                        Text(desc).font(DeliceTypography.body(size: 15))
                            .foregroundStyle(DeliceColors.foreground)
                    }

                    Text(String(localized: "course.curriculum", defaultValue: "Curriculum"))
                        .font(DeliceTypography.displayBold(size: 20))

                    ChapterAccordionView(
                        chapters: course.chapters,
                        isEnrolled: course.isEnrolled
                    ) { _, lesson in
                        onLessonSelected(course.id, lesson.id)
                    }

                    if !course.isEnrolled {
                        Button(String(localized: "course.enrollCTA", defaultValue: "Enroll — €\(Int(course.price))")) {
                            // Phase 2 work — StoreKit IAP. For now a no-op.
                        }
                        .buttonStyle(DeliceButtonStyle.primary)
                    }
                }
                .padding(DeliceSpacing.lg)
            } else if viewModel.isLoading {
                ProgressView().padding(.top, DeliceSpacing.xxl)
            } else if let error = viewModel.errorMessage {
                Text(error).foregroundStyle(DeliceColors.destructive)
                    .padding(DeliceSpacing.lg)
            }
        }
        .background(DeliceColors.background)
        .task { await viewModel.load() }
    }
}
