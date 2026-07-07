import SwiftUI
import DesignSystem

struct AIChatBubble: View {
    let message: AIChatMessage

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.role == .user { Spacer(minLength: 40) }
            if message.role == .assistant {
                Image(systemName: "sparkles")
                    .font(DeliceTypography.bodySemibold(size: 12))
                    .foregroundStyle(DeliceColors.brandAccent)
                    .padding(.bottom, 8)
                    .accessibilityHidden(true)
            }
            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 2) {
                Text(message.text)
                    .font(DeliceTypography.body(size: 15))
                    .foregroundStyle(message.role == .user ? .white : DeliceColors.foreground)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(bubbleBackground)
                    .clipShape(bubbleShape)
            }
            if message.role == .assistant { Spacer(minLength: 40) }
        }
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if message.role == .user {
            DeliceColors.brandPrimary
        } else {
            DeliceColors.cardSurface
        }
    }

    private var bubbleShape: some Shape {
        let corner: CGFloat = 16
        return UnevenRoundedRectangle(
            topLeadingRadius: corner,
            bottomLeadingRadius: message.role == .user ? corner : 4,
            bottomTrailingRadius: message.role == .user ? 4 : corner,
            topTrailingRadius: corner,
            style: .continuous
        )
    }
}
