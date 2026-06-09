import SwiftUI
import DesignSystem
import Networking

public struct LessonScreen: View {
    @Bindable var viewModel: LessonViewModel
    @State private var quizVM: QuizViewModel?
    @State private var lastReportedSecond: Int = -1

    public init(viewModel: LessonViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                if let lesson = viewModel.lesson {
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
                    }
                    #endif

                    Text(lesson.title)
                        .font(DeliceTypography.displayBold(size: 24))
                        .foregroundStyle(DeliceColors.brandPrimary)

                    if let description = lesson.description {
                        Text(description).font(DeliceTypography.body(size: 15))
                    }

                    if let quiz = lesson.quiz, quiz.enabled, !quiz.questions.isEmpty {
                        Divider()
                        QuizView(viewModel: ensureQuiz(quiz)) { /* onPassed */ }
                    }
                } else if viewModel.isLoading {
                    ProgressView().padding(.top, DeliceSpacing.xxl)
                } else if let err = viewModel.errorMessage {
                    Text(err).foregroundStyle(DeliceColors.destructive)
                }
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
        .task { await viewModel.load() }
    }

    private func ensureQuiz(_ quiz: LessonQuiz) -> QuizViewModel {
        if let existing = quizVM { return existing }
        let vm = QuizViewModel(quiz: quiz)
        quizVM = vm
        return vm
    }
}
