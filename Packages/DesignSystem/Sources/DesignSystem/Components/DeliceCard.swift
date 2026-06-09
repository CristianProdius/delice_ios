import SwiftUI

public struct DeliceCard<Content: View>: View {
    private let content: Content
    private let padding: CGFloat

    public init(padding: CGFloat = DeliceSpacing.lg, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(DeliceColors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: DeliceRadius.xl)
                    .strokeBorder(DeliceColors.foreground.opacity(0.08), lineWidth: 1)
            )
            .deliceCardShadow()
    }
}
