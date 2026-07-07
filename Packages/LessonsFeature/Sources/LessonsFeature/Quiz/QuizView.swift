import SwiftUI
import DesignSystem
import Networking

public struct QuizView: View {
    @Bindable var viewModel: QuizViewModel
    public var onPassed: () -> Void

    public init(viewModel: QuizViewModel, onPassed: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onPassed = onPassed
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
            if let title = viewModel.quiz.title {
                Text(title).font(DeliceTypography.displayBold(size: 20))
            }

            ForEach(viewModel.quiz.questions) { question in
                questionCard(question)
            }

            if viewModel.isSubmitted {
                resultBanner
                Button(appString(localized: "quiz.tryAgain", defaultValue: "Try again")) {
                    viewModel.retry()
                }
                .buttonStyle(DeliceButtonStyle.secondary)
            } else {
                Button(appString(localized: "quiz.checkAnswers", defaultValue: "Check answers")) {
                    viewModel.submit()
                    if viewModel.didPass { onPassed() }
                }
                .buttonStyle(DeliceButtonStyle.primary)
            }
        }
    }

    @ViewBuilder
    private var resultBanner: some View {
        let passed = viewModel.didPass
        HStack(spacing: DeliceSpacing.md) {
            Image(systemName: passed ? "checkmark.seal.fill" : "xmark.octagon.fill")
                .foregroundStyle(passed ? DeliceColors.skillLevelBeginner : DeliceColors.destructive)
            VStack(alignment: .leading) {
                Text(passed ? appString(localized: "quiz.passed", defaultValue: "Passed")
                            : appString(localized: "quiz.failed", defaultValue: "Not quite"))
                    .font(DeliceTypography.bodySemibold(size: 15))
                Text("\(viewModel.score)% \(appString(localized: "quiz.scoreCorrect", defaultValue: "correct"))")
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
            }
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
    }

    @ViewBuilder
    private func questionCard(_ q: QuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.md) {
            Text(q.prompt)
                .font(DeliceTypography.bodySemibold(size: 15))

            ForEach(q.options) { option in
                let selected = viewModel.selections[q.id]?.contains(option.id) ?? false
                let revealCorrect = viewModel.isSubmitted && option.isCorrect
                let revealIncorrect = viewModel.isSubmitted && selected && !option.isCorrect
                Button {
                    if !viewModel.isSubmitted { viewModel.select(questionId: q.id, optionId: option.id) }
                } label: {
                    HStack {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selected ? DeliceColors.brandPrimaryText : DeliceColors.mutedFG)
                        Text(option.label).font(DeliceTypography.body(size: 14))
                            .foregroundStyle(DeliceColors.foreground)
                        Spacer()
                        if revealCorrect { Image(systemName: "checkmark").foregroundStyle(DeliceColors.skillLevelBeginner) }
                        if revealIncorrect { Image(systemName: "xmark").foregroundStyle(DeliceColors.destructive) }
                    }
                    .padding(DeliceSpacing.md)
                    .background(rowBackground(selected: selected, revealCorrect: revealCorrect, revealIncorrect: revealIncorrect))
                    .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
                }
                .buttonStyle(.plain)
            }

            if viewModel.isSubmitted, let explanation = q.explanation {
                Text(explanation)
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .padding(.top, DeliceSpacing.xs)
            }
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
    }

    private func rowBackground(selected: Bool, revealCorrect: Bool, revealIncorrect: Bool) -> Color {
        if revealCorrect { return DeliceColors.skillLevelBeginner.opacity(0.12) }
        if revealIncorrect { return DeliceColors.destructive.opacity(0.12) }
        if selected { return DeliceColors.brandAccent.opacity(0.15) }
        return DeliceColors.background.opacity(0.5)
    }
}
