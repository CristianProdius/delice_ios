import Foundation

/// The language code the user has chosen for the app (persisted by `LocaleStore` under
/// "app.locale"), falling back to the device language, then English.
public func appLanguageCode() -> String {
    UserDefaults.standard.string(forKey: "app.locale")
        ?? (Locale.current.language.languageCode?.identifier ?? "en")
}

/// The `.lproj` bundle for the currently-selected app language, falling back to `.main`.
public func appLanguageBundle() -> Bundle {
    if let path = Bundle.main.path(forResource: appLanguageCode(), ofType: "lproj"),
       let bundle = Bundle(path: path) {
        return bundle
    }
    return .main
}

/// App-wide localized lookup that honors the user's chosen language at runtime by resolving
/// against that language's bundle (not the launch-time bundle). This is required because
/// `String(localized:)` otherwise reads `Bundle.main`'s fixed launch localization. Drop-in
/// replacement for `String(localized:defaultValue:)`; pair with rebuilding the view tree on
/// language change so every call re-resolves.
public func appString(localized key: StaticString,
                      defaultValue: String.LocalizationValue,
                      table: String? = nil,
                      comment: StaticString? = nil) -> String {
    String(localized: key,
           defaultValue: defaultValue,
           table: table,
           bundle: appLanguageBundle(),
           locale: Locale(identifier: appLanguageCode()),
           comment: comment)
}
