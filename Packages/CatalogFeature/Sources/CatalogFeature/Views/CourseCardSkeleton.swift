import SwiftUI
import DesignSystem

struct CourseCardSkeleton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse: Bool = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background placeholder
            DeliceColors.cardSurface
                .frame(maxWidth: .infinity)
                .frame(height: 340)

            // Top badge placeholders
            VStack {
                HStack {
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.08))
                        .frame(width: 100, height: 22)
                    Spacer()
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.08))
                        .frame(width: 80, height: 22)
                }
                Spacer()
            }
            .padding(DeliceSpacing.md)

            // Bottom content placeholders
            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                Rectangle()
                    .fill(DeliceColors.foreground.opacity(0.10))
                    .frame(width: 32, height: 2)

                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 22)
                    .padding(.trailing, 60)

                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 14)
                    .padding(.trailing, 100)

                HStack(spacing: DeliceSpacing.md) {
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.08))
                        .frame(width: 60, height: 14)
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.08))
                        .frame(width: 80, height: 14)
                    Spacer()
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.10))
                        .frame(width: 60, height: 24)
                }
                .padding(.top, 2)
            }
            .padding(DeliceSpacing.lg)
        }
        .frame(height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(DeliceColors.foreground.opacity(0.08), lineWidth: 1)
        )
        .opacity(pulse ? 0.55 : 1.0)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
            value: pulse
        )
        .onAppear { pulse = true }
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 16) {
        CourseCardSkeleton()
        CourseCardSkeleton()
    }
    .padding()
}
