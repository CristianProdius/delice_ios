import SwiftUI

public enum DeliceSpacing {
    public static let xs:  CGFloat = 4
    public static let sm:  CGFloat = 8
    public static let md:  CGFloat = 12
    public static let lg:  CGFloat = 16
    public static let xl:  CGFloat = 24
    public static let xxl: CGFloat = 32
}

public enum DeliceRadius {
    public static let sm: CGFloat = 6
    public static let md: CGFloat = 8
    public static let lg: CGFloat = 10   // matches web --radius (0.625rem)
    public static let xl: CGFloat = 14
}

public struct DeliceShadow: ViewModifier {
    public init() {}
    public func body(content: Content) -> some View {
        content.shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

public extension View {
    func deliceCardShadow() -> some View { modifier(DeliceShadow()) }
}
