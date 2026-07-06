import Foundation
import Observation

public enum AppLocale: String, CaseIterable, Identifiable, Sendable {
    case en, ro, ru
    public var id: String { rawValue }
    public var displayName: String {
        switch self {
        case .en: "English"
        case .ro: "Română"
        case .ru: "Русский"
        }
    }
}

@Observable
public final class LocaleStore {
    private let key = "app.locale"
    private let defaults: UserDefaults

    public var current: AppLocale {
        didSet {
            defaults.set(current.rawValue, forKey: key)
            // Persist for the OS too (affects system-resolved strings on next launch). Live,
            // in-session switching is handled by `appString(...)` reading `app.locale` + a
            // view-tree rebuild keyed on the locale.
            UserDefaults.standard.set([current.rawValue], forKey: "AppleLanguages")
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let raw = defaults.string(forKey: key), let loc = AppLocale(rawValue: raw) {
            self.current = loc
        } else {
            // Web defaults to English; we match that.
            let device = Locale.current.language.languageCode?.identifier ?? "en"
            self.current = AppLocale(rawValue: device) ?? .en
        }
    }
}
