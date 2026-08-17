import Foundation

enum L10n {
    static var languageCode: String {
        let stored = UserDefaults.standard.string(forKey: "geomenow.language") ?? "en"
        return stored.hasPrefix("ar") ? "ar" : "en"
    }

    static func bundle(from base: Bundle = .main) -> Bundle {
        if let path = base.path(forResource: languageCode, ofType: "lproj"),
           let localized = Bundle(path: path) {
            return localized
        }
        return base
    }

    static func string(_ key: String, table: String? = nil, bundle: Bundle = .main) -> String {
        Self.bundle(from: bundle).localizedString(forKey: key, value: key, table: table)
    }

    static func format(_ key: String, _ args: CVarArg..., bundle: Bundle = .main) -> String {
        let locale = Locale(identifier: languageCode)
        return String(format: self.string(key, bundle: bundle), locale: locale, arguments: args)
    }
}
