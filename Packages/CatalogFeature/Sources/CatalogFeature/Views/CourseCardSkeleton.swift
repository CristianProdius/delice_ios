import SwiftUI
import DesignSystem

struct CourseCardSkeleton: View {
    let width: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse: Bool = false

    init(width: CGFloat? = nil) {
        self.width = width
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DeliceColors.foreground.opacity(0.08)
                .frame(width: width, height: width)

            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.10))
                    .frame(height: 14)
                    .padding(.trailing, 40)
                RoundedRectangle(cornerRadius: 4)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: 10)
                    .padding(.trailing, 80)
                HStack {
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.10))
                        .frame(width: 50, height: 14)
                    Spacer()
                    Capsule()
                        .fill(DeliceColors.foreground.opacity(0.08))
                        .frame(width: 30, height: 12)
                }
                .padding(.top, 2)
            }
            .padding(DeliceSpacing.md)
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
        .opacity(pulse ? 0.55 : 1.0)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
            value: pulse
        )
        .onAppear { pulse = true }
        .accessibilityHidden(true)
        .frame(width: width)
    }
}

#Preview {
    VStack(spacing: 16) {
        CourseCardSkeleton()
        CourseCardSkeleton()
    }
    .padding()
}
