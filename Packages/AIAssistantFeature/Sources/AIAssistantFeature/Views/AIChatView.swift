import SwiftUI
import DesignSystem

public struct AIChatView: View {
    @Bindable var viewModel: AIChatViewModel
    @FocusState private var inputFocused: Bool

    public init(viewModel: AIChatViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        messageList
            .background(DeliceColors.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) {
                inputBar
            }
            .navigationTitle(appString(localized: "ai.title", defaultValue: "Délice AI"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(DeliceColors.brandAccent)
                        Text(appString(localized: "ai.title", defaultValue: "Délice AI"))
                            .font(DeliceTypography.bodySemibold(size: 15))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                    }
                }
                ToolbarItem(placement: .keyboard) {
                    HStack {
                        Spacer()
                        Button(appString(localized: "common.done", defaultValue: "Done")) {
                            inputFocused = false
                        }
                    }
                }
            }
            #endif
            .task { await viewModel.loadContextualPrompts() }
    }

    @ViewBuilder
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: DeliceSpacing.sm) {
                    ForEach(viewModel.messages) { msg in
                        AIChatBubble(message: msg).id(msg.id)
                    }
                    if viewModel.shouldShowStarterPrompts {
                        starterPrompts
                    }
                    if viewModel.isThinking {
                        AITypingIndicator().id("typing")
                    }
                    if let err = viewModel.errorMessage {
                        Text(err)
                            .font(DeliceTypography.body(size: 12))
                            .foregroundStyle(DeliceColors.destructive)
                            .multilineTextAlignment(.center)
                            .padding(.top, DeliceSpacing.xs)
                    }
                }
                .padding(DeliceSpacing.lg)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                withAnimation(DeliceMotion.standard) {
                    proxy.scrollTo(viewModel.messages.last?.id ?? UUID(), anchor: .bottom)
                }
            }
            .onChange(of: viewModel.isThinking) { _, isOn in
                if isOn {
                    withAnimation(DeliceMotion.standard) {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }

    private var starterPrompts: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            Text(appString(localized: "ai.tryAsking", defaultValue: "Try asking"))
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
                .tracking(1.5)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DeliceSpacing.sm) {
                    ForEach(viewModel.visibleStarterPrompts) { prompt in
                        Button {
                            inputFocused = false
                            Task { await viewModel.sendStarterPrompt(prompt) }
                        } label: {
                            HStack(spacing: DeliceSpacing.xs) {
                                Image(systemName: prompt.systemImage)
                                    .font(DeliceTypography.bodySemibold(size: 12))
                                    .accessibilityHidden(true)
                                Text(prompt.title)
                                    .font(DeliceTypography.bodySemibold(size: 13))
                            }
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                            .padding(.horizontal, DeliceSpacing.md)
                            .frame(minHeight: 44)
                            .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.18)))
                            .overlay(
                                Capsule().strokeBorder(DeliceColors.brandAccent.opacity(0.32), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(prompt.title))
                    }
                }
            }
            .scrollClipDisabled()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, DeliceSpacing.sm)
        .id("starter-prompts")
    }

    @ViewBuilder
    private var inputBar: some View {
        HStack(spacing: DeliceSpacing.sm) {
            TextField(
                appString(localized: "ai.inputPlaceholder",
                       defaultValue: "Ask about chocolate, tempering, recipes…"),
                text: $viewModel.input,
                axis: .vertical
            )
            .lineLimit(1...4)
            .font(DeliceTypography.body(size: 15))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(DeliceColors.cardSurface)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(DeliceColors.foreground.opacity(0.10), lineWidth: 1))
            .focused($inputFocused)
            .submitLabel(.send)
            .onSubmit { Task { await viewModel.sendMessage() } }

            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: viewModel.isThinking ? "ellipsis" : "arrow.up")
                    .font(DeliceTypography.bodySemibold(size: 16))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(DeliceColors.brandPrimary))
            }
            .frame(minWidth: 44, minHeight: 44)   // 44pt HIG touch target; glyph circle stays 40pt
            .contentShape(Rectangle())
            .disabled(viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking)
            .opacity((viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking) ? 0.5 : 1.0)
            .accessibilityLabel(Text(appString(localized: "ai.send", defaultValue: "Send")))
        }
        .padding(.horizontal, DeliceSpacing.lg)
        .padding(.vertical, DeliceSpacing.sm)
        .background(
            VStack(spacing: 0) {
                DeliceColors.separator.opacity(0.45).frame(height: 0.5)
                DeliceColors.background
            }
            .ignoresSafeArea()
        )
    }
}
