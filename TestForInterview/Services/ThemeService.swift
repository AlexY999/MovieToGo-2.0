import UIKit

enum Theme: Int {
    case system = 0
    case light = 1
    case dark = 2

    var userInterfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system:
            return .unspecified
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

class ThemeService {

    static let shared = ThemeService()

    private let themeKey = "selectedTheme"
    private let defaults = UserDefaults.standard

    private init() {}

    var currentTheme: Theme {
        get {
            let rawValue = defaults.integer(forKey: themeKey)
            return Theme(rawValue: rawValue) ?? .system
        }
        set {
            defaults.set(newValue.rawValue, forKey: themeKey)
            applyTheme(newValue)
        }
    }

    func applyCurrentTheme() {
        applyTheme(currentTheme)
    }

    func toggleTheme() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return
        }

        let currentStyle = windowScene.windows.first?.overrideUserInterfaceStyle ?? .unspecified

        let effectiveStyle: UIUserInterfaceStyle
        if currentStyle == .unspecified {
            effectiveStyle = windowScene.windows.first?.traitCollection.userInterfaceStyle ?? .light
        } else {
            effectiveStyle = currentStyle
        }

        let newTheme: Theme = effectiveStyle == .dark ? .light : .dark
        currentTheme = newTheme
    }

    private func applyTheme(_ theme: Theme) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return
        }

        windowScene.windows.forEach { window in
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                window.overrideUserInterfaceStyle = theme.userInterfaceStyle
            }
        }
    }
}
