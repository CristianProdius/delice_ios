import SwiftUI
import DesignSystem

struct EnrolledCourseRowSkeleton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse: Bool = false

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            RoundedRectangle(cornerRadius: DeliceRadius.md)
                .fill(DeliceColors.foreground.opacity(0.08))
                .frame(width: 80, height: 80)

            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(height: 14)
                    .padding(.trailing, 60)
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: 10)
                    .padding(.trailing, 120)
                Capsule()
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: 4)
            }

            Spacer()

            Circle()
                .fill(DeliceColors.foreground.opacity(0.08))
                .frame(width: 40, height: 40)
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .opacity(pulse ? 0.55 : 1.0)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
            value: pulse
        )
        .onAppear { pulse = true }
        .accessibilityHidden(true)
    }
}
