import SwiftUI
import DesignSystem

struct AITypingIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: Double = 0

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            Image(systemName: "sparkles")
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(DeliceColors.brandAccent)
                .padding(.bottom, 8)
                .accessibilityHidden(true)

            HStack(spacing: 4) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(DeliceColors.brandPrimaryText.opacity(0.55))
                        .frame(width: 6, height: 6)
                        .scaleEffect(scale(for: i))
                        .animation(
                            reduceMotion ? nil :
                                .easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.18),
                            value: phase
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(DeliceColors.cardSurface)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 16,
                    bottomLeadingRadius: 4,
                    bottomTrailingRadius: 16,
                    topTrailingRadius: 16,
                    style: .continuous
                )
            )
            Spacer(minLength: 40)
        }
        .onAppear { phase = 1 }
        .accessibilityLabel(Text("Assistant is typing"))
    }

    private func scale(for i: Int) -> CGFloat {
        phase == 0 ? 0.6 : 1.0
    }
}
