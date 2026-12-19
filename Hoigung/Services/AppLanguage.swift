import Foundation

enum AppLanguage: String {
    case system = ""
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    static let atLaunch = preference

    static var preference: Self {
        guard let identifier = Bundle.main.bundleIdentifier,
            let domain = UserDefaults.standard.persistentDomain(forName: identifier),
            let language = (domain["AppleLanguages"] as? [String])?.first
        else { return .system }
        return Self(rawValue: language) ?? .system
    }

    func save() {
        if self == .system {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([rawValue], forKey: "AppleLanguages")
        }
    }
}
