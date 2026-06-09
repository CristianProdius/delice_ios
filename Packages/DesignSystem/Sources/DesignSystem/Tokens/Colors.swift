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

    // Amber accent gradient (web "amber-400 → amber-500")
    public static let amberGradientStart = Color(red: 0.984, green: 0.749, blue: 0.141)
    public static let amberGradientEnd   = Color(red: 0.961, green: 0.620, blue: 0.043)

    // Skill level signaling
    public static let skillLevelBeginner     = Color(red: 0.13, green: 0.65, blue: 0.34)
    public static let skillLevelIntermediate = Color(red: 0.95, green: 0.62, blue: 0.07)
    public static let skillLevelAdvanced     = Color(red: 0.83, green: 0.18, blue: 0.18)
}
