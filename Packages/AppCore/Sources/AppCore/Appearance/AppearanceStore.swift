import Foundation
import Observation
import SwiftUI
import DesignSystem

public enum AppAppearance: String, CaseIterable, Identifiable, Sendable {
    case light, dark, system

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .light:  appString(localized: "appearance.light", defaultValue: "Light")
        case .dark:   appString(localized: "appearance.dark", defaultValue: "Dark")
        case .system: appString(localized: "appearance.system", defaultValue: "System")
        }
    }

    public var colorScheme: ColorScheme? {
        switch self {
        case .light:  .light
        case .dark:   .dark
        case .system: nil
        }
    }
}

@Observable
public final class AppearanceStore {
    private let key = "app.appearance"
    private let defaults: UserDefaults

    public var current: AppAppearance {
        didSet {
            defaults.set(current.rawValue, forKey: key)
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let raw = defaults.string(forKey: key),
           let appearance = AppAppearance(rawValue: raw) {
            self.current = appearance
        } else {
            // Default to light, per product spec.
            self.current = .light
        }
    }
}
