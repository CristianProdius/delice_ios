import SwiftUI
import DesignSystem

struct ProfileSettingsGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            Text(title.uppercased())
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
                .tracking(1.5)
                .padding(.horizontal, DeliceSpacing.md)

            VStack(spacing: 0) {
                content
            }
            .background(DeliceColors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DeliceRadius.lg)
                    .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
            )
        }
    }
}
