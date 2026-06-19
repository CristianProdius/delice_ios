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
            .navigationTitle(String(localized: "ai.title", defaultValue: "Délice AI"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(DeliceColors.brandAccent)
                        Text(String(localized: "ai.title", defaultValue: "Délice AI"))
                            .font(DeliceTypography.bodySemibold(size: 15))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                    }
                }
                ToolbarItem(placement: .keyboard) {
                    HStack {
                        Spacer()
                        Button(String(localized: "common.done", defaultValue: "Done")) {
                            inputFocused = false
                        }
                    }
                }
            }
            #endif
    }

    @ViewBuilder
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: DeliceSpacing.sm) {
                    ForEach(viewModel.messages) { msg in
                        AIChatBubble(message: msg).id(msg.id)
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
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo(viewModel.messages.last?.id ?? UUID(), anchor: .bottom)
                }
            }
            .onChange(of: viewModel.isThinking) { _, isOn in
                if isOn {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo("typing", anchor: .bottom)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var inputBar: some View {
        HStack(spacing: DeliceSpacing.sm) {
            TextField(
                String(localized: "ai.inputPlaceholder",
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
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(DeliceColors.brandPrimary))
            }
            .frame(minWidth: 44, minHeight: 44)   // 44pt HIG touch target; glyph circle stays 40pt
            .contentShape(Rectangle())
            .disabled(viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking)
            .opacity((viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isThinking) ? 0.5 : 1.0)
            .accessibilityLabel(Text(String(localized: "ai.send", defaultValue: "Send")))
        }
        .padding(.horizontal, DeliceSpacing.lg)
        .padding(.vertical, DeliceSpacing.sm)
        .background(.ultraThinMaterial)
    }
}
