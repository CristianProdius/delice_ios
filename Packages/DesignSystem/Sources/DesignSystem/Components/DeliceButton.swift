import SwiftUI

public enum DeliceButtonVariant: Equatable, Sendable {
    case primary, secondary, ghost, destructive
}

public struct DeliceButtonStyle: ButtonStyle {
    public let variant: DeliceButtonVariant
    public let size: CGFloat

    public init(variant: DeliceButtonVariant, size: CGFloat = 16) {
        self.variant = variant
        self.size = size
    }

    public static let primary     = DeliceButtonStyle(variant: .primary)
    public static let secondary   = DeliceButtonStyle(variant: .secondary)
    public static let ghost       = DeliceButtonStyle(variant: .ghost)
    public static let destructive = DeliceButtonStyle(variant: .destructive)

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DeliceTypography.bodySemibold(size: size))
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.vertical, DeliceSpacing.md)
            .frame(maxWidth: .infinity)
            .foregroundStyle(foreground)
            .background(background(pressed: configuration.isPressed))
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
            .overlay(border)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch variant {
        case .primary, .destructive: return .white
        case .secondary:             return DeliceColors.brandPrimaryText
        case .ghost:                 return DeliceColors.foreground
        }
    }

    private func background(pressed: Bool) -> Color {
        switch variant {
        case .primary:     return DeliceColors.brandPrimary
        case .secondary:   return DeliceColors.brandAccent.opacity(0.2)
        case .ghost:       return Color.clear
        case .destructive: return DeliceColors.destructive
        }
    }

    @ViewBuilder
    private var border: some View {
        if variant == .secondary || variant == .ghost {
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.brandPrimaryText.opacity(variant == .ghost ? 0.15 : 0.4), lineWidth: 1)
        }
    }
}
