import SwiftUI
import DesignSystem
import Networking

public struct ChapterAccordionView: View {
    let chapters: [Chapter]
    let isEnrolled: Bool
    public var onLessonTap: (Chapter, LessonSummary) -> Void

    @State private var expanded: Set<String>

    public init(chapters: [Chapter], isEnrolled: Bool, onLessonTap: @escaping (Chapter, LessonSummary) -> Void) {
        self.chapters = chapters
        self.isEnrolled = isEnrolled
        self.onLessonTap = onLessonTap
        // Web expands first chapter by default
        _expanded = State(initialValue: Set(chapters.prefix(1).map(\.id)))
    }

    public var body: some View {
        VStack(spacing: DeliceSpacing.sm) {
            ForEach(chapters.sorted(by: { $0.position < $1.position })) { chapter in
                chapterRow(chapter)
            }
        }
    }

    @ViewBuilder
    private func chapterRow(_ chapter: Chapter) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                if expanded.contains(chapter.id) { expanded.remove(chapter.id) }
                else { expanded.insert(chapter.id) }
            } label: {
                HStack {
                    Text("\(chapter.position). \(chapter.title)")
                        .font(DeliceTypography.bodySemibold(size: 15))
                        .foregroundStyle(DeliceColors.foreground)
                    Spacer()
                    Text("\(chapter.lessons.count) lessons")
                        .font(DeliceTypography.body(size: 12))
                        .foregroundStyle(DeliceColors.mutedFG)
                    Image(systemName: expanded.contains(chapter.id) ? "chevron.up" : "chevron.down")
                        .foregroundStyle(DeliceColors.mutedFG)
                }
                .padding(DeliceSpacing.md)
            }
            .buttonStyle(.plain)

            if expanded.contains(chapter.id) {
                VStack(spacing: 0) {
                    ForEach(chapter.lessons.sorted(by: { $0.position < $1.position })) { lesson in
                        lessonRow(chapter: chapter, lesson: lesson)
                        if lesson.id != chapter.lessons.last?.id {
                            Divider().padding(.leading, DeliceSpacing.lg)
                        }
                    }
                }
            }
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
    }

    @ViewBuilder
    private func lessonRow(chapter: Chapter, lesson: LessonSummary) -> some View {
        let canOpen = isEnrolled || lesson.isPreview

        if canOpen {
            Button { onLessonTap(chapter, lesson) } label: {
                lessonRowContent(lesson: lesson, canOpen: canOpen)
            }
            .padding(DeliceSpacing.md)
            .buttonStyle(.plain)
            .accessibilityHint(Text(appString(localized: "course.openLessonHint",
                                           defaultValue: "Open the lesson")))
        } else {
            lessonRowContent(lesson: lesson, canOpen: canOpen)
                .padding(DeliceSpacing.md)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text("\(lesson.title), \(appString(localized: "course.locked", defaultValue: "Locked"))"))
                .accessibilityHint(Text(appString(localized: "course.lockedHint",
                                               defaultValue: "Enroll in the course to unlock this lesson when enrollment is available.")))
        }
    }

    private func lessonRowContent(lesson: LessonSummary, canOpen: Bool) -> some View {
        HStack(spacing: DeliceSpacing.md) {
            Image(systemName: canOpen ? "play.circle.fill" : "lock.fill")
                .font(DeliceTypography.bodySemibold(size: 14))
                .foregroundStyle(canOpen ? DeliceColors.brandPrimaryText : DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(lesson.title)
                .font(DeliceTypography.body(size: 14))
                .foregroundStyle(DeliceColors.foreground)
            Spacer()
            if !canOpen {
                Text(appString(localized: "course.locked", defaultValue: "Locked"))
                    .font(DeliceTypography.bodySemibold(size: 11))
                    .foregroundStyle(DeliceColors.mutedFG)
            } else if let d = lesson.duration {
                Text(d)
                    .font(DeliceTypography.body(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
            }
        }
    }
}
