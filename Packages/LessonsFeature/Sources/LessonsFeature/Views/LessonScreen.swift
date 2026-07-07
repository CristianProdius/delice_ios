import SwiftUI
import DesignSystem
import Networking

public struct LessonScreen: View {
    @Bindable var viewModel: LessonViewModel
    @State private var quizVM: QuizViewModel?
    @State private var lastReportedSecond: Int = -1
    @State private var didCompleteVideo: Bool = false
    @State private var didPassQuiz: Bool = false

    public var onNextLesson: ((String) -> Void)?

    public init(viewModel: LessonViewModel,
                onNextLesson: ((String) -> Void)? = nil) {
        self.viewModel = viewModel
        self.onNextLesson = onNextLesson
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if viewModel.notEnrolled {
                    notEnrolledState
                } else if let lesson = viewModel.lesson {
                    contentBody(lesson: lesson)
                } else if viewModel.isLoading {
                    loadingPlaceholder
                } else if let err = viewModel.errorMessage {
                    errorState(err)
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
        .navigationTitle(viewModel.lesson?.title ?? "")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task { await viewModel.load() }
    }

    private var notEnrolledState: some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "lock.fill")
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
            Text(appString(localized: "lesson.notEnrolledTitle",
                        defaultValue: "Enrollment required"))
                .font(DeliceTypography.bodySemibold(size: 18))
                .foregroundStyle(DeliceColors.foreground)
            Text(viewModel.errorMessage ?? String(
                localized: "lesson.notEnrolled",
                defaultValue: "This lesson is only available to enrolled students."
            ))
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Text(appString(localized: "lesson.notEnrolledHint",
                        defaultValue: "Return to the course page to check access details or start with an available preview lesson."))
                .font(DeliceTypography.body(size: 13))
                .foregroundStyle(DeliceColors.mutedFG)
                .multilineTextAlignment(.center)
                .padding(.top, DeliceSpacing.xs)
        }
        .padding(DeliceSpacing.lg)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .fill(DeliceColors.cardSurface)
        )
        .padding(.top, DeliceSpacing.xxl)
    }

    @ViewBuilder
    private func contentBody(lesson: LessonDetail) -> some View {
        VStack(spacing: DeliceSpacing.lg) {
            #if canImport(AVKit)
            if let url = lesson.videoURL {
                VideoPlayerView(
                    url: url,
                    onProgress: { current, total in
                        guard current != lastReportedSecond, total > 0 else { return }
                        lastReportedSecond = current
                        let pct = (Double(current) / Double(total)) * 100
                        Task { await viewModel.reportProgress(seconds: current, percent: pct, completed: false) }
                    },
                    onEnded: {
                        didCompleteVideo = true
                        Task {
                            await viewModel.reportProgress(
                                seconds: lesson.durationSeconds ?? lastReportedSecond,
                                percent: 100, completed: true
                            )
                        }
                    }
                )
                .aspectRatio(16/9, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
                .deliceCardShadow()
            }
            #endif

            LessonHeaderCard(
                lesson: lesson,
                isCompleted: didCompleteVideo || didPassQuiz
            )

            if let quiz = lesson.quiz, quiz.enabled, !quiz.questions.isEmpty {
                SectionAccent()

                VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                    HStack(spacing: 8) {
                        Rectangle()
                            .fill(DeliceColors.brandAccent)
                            .frame(width: 18, height: 1.5)
                        Text(appString(localized: "lesson.quizEyebrow",
                                    defaultValue: "KNOWLEDGE CHECK"))
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .foregroundStyle(DeliceColors.brandAccent)
                            .tracking(2.5)
                    }

                    QuizView(viewModel: ensureQuiz(quiz)) {
                        didPassQuiz = true
                    }
                }
            }

            if (didPassQuiz || didCompleteVideo), let nextID = lesson.nextLessonId, onNextLesson != nil {
                Button {
                    onNextLesson?(nextID)
                } label: {
                    HStack(spacing: 6) {
                        Text(appString(localized: "lesson.next",
                                    defaultValue: "Continue to next lesson"))
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(DeliceButtonStyle.primary)
                .padding(.top, DeliceSpacing.sm)
            }
        }
    }

    private var loadingPlaceholder: some View {
        VStack(spacing: DeliceSpacing.lg) {
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .fill(DeliceColors.cardSurface)
                .aspectRatio(16/9, contentMode: .fit)
            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                RoundedRectangle(cornerRadius: DeliceRadius.sm)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(height: 20)
                    .padding(.trailing, 60)
                RoundedRectangle(cornerRadius: DeliceRadius.sm)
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
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(err)
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(appString(localized: "common.retry",
                          defaultValue: "Retry")) {
                Task { await viewModel.load() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
    }

    private func ensureQuiz(_ quiz: LessonQuiz) -> QuizViewModel {
        if let existing = quizVM { return existing }
        let vm = QuizViewModel(quiz: quiz)
        quizVM = vm
        return vm
    }
}
