import UIKit
import SwiftUI

extension UIFont {

    static func roboto(size: CGFloat, weight: Weight = .regular) -> UIFont {
        let fontName: String

        switch weight {
        case .thin:
            fontName = "Roboto-Thin"
        case .light:
            fontName = "Roboto-Light"
        case .regular:
            fontName = "Roboto-Regular"
        case .medium:
            fontName = "Roboto-Medium"
        case .semibold:
            fontName = "Roboto-Medium"
        case .bold:
            fontName = "Roboto-Bold"
        case .heavy, .black:
            fontName = "Roboto-Black"
        default:
            fontName = "Roboto-Regular"
        }

        return UIFont(name: fontName, size: size) ?? UIFont.systemFont(ofSize: size, weight: weight)
    }
}

extension Font {

    static func roboto(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let fontName: String

        switch weight {
        case .thin:
            fontName = "Roboto-Thin"
        case .light:
            fontName = "Roboto-Light"
        case .regular:
            fontName = "Roboto-Regular"
        case .medium:
            fontName = "Roboto-Medium"
        case .semibold:
            fontName = "Roboto-Medium"
        case .bold:
            fontName = "Roboto-Bold"
        case .heavy, .black:
            fontName = "Roboto-Black"
        default:
            fontName = "Roboto-Regular"
        }

        return Font.custom(fontName, size: size)
    }
}
