import SwiftUI

public struct ProgressRing: View {
    public let progress: Double  // 0...1
    public let lineWidth: CGFloat
    public let size: CGFloat

    public init(progress: Double, lineWidth: CGFloat = 6, size: CGFloat = 44) {
        self.progress = max(0, min(1, progress))
        self.lineWidth = lineWidth
        self.size = size
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(DeliceColors.brandPrimary.opacity(0.12), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(DeliceColors.brandPrimary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.4), value: progress)
            Text("\(Int(progress * 100))%")
                .font(DeliceTypography.bodySemibold(size: max(10, size * 0.28)))
                .foregroundStyle(DeliceColors.brandPrimaryText)
        }
        .frame(width: size, height: size)
    }
}
