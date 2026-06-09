import SwiftUI

public enum DeliceColors {
    public static let brandPrimary  = Color(red: 0.271, green: 0.110, blue: 0.082) // #451C15
    public static let brandAccent   = Color(red: 0.831, green: 0.647, blue: 0.455) // #D4A574

    #if canImport(UIKit)
    public static let background    = Color(.systemBackground)
    public static let foreground    = Color(.label)
    public static let secondaryFG   = Color(.secondaryLabel)
    public static let mutedFG       = Color(.tertiaryLabel)
    public static let cardSurface   = Color(.secondarySystemBackground)
    public static let separator     = Color(.separator)
    #else
    public static let background    = Color.white
    public static let foreground    = Color.primary
    public static let secondaryFG   = Color.secondary
    public static let mutedFG       = Color.gray
    public static let cardSurface   = Color(white: 0.95)
    public static let separator     = Color.gray
    #endif

    public static let destructive   = Color(red: 0.85, green: 0.20, blue: 0.20)
}
