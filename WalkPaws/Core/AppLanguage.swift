import Foundation
import Observation

/// Idioma de la app. Las pantallas que usan `tr` se actualizan solas al cambiarlo.
@Observable
final class AppLanguage
{
    enum Option: String, CaseIterable
    {
        case es, fr, de, en
        
        /// Cada idioma se escribe en su propio idioma.
        var name: String
        {
            switch self
            {
            case .es: "Español"
            case .fr: "Français"
            case .de: "Deutsch"
            case .en: "English"
            }
        }
    }
    
    static let shared = AppLanguage()
    
    var current: Option
    {
        didSet
        {
            // iOS lo lee al abrir la app: así también cambian el selector de fotos y los permisos.
            UserDefaults.standard.set([current.rawValue], forKey: "AppleLanguages")
        }
    }
    
    var locale: Locale { Locale(identifier: current.rawValue) }
    
    fileprivate var bundle: Bundle
    {
        Bundle.main.path(forResource: current.rawValue, ofType: "lproj").flatMap { Bundle(path: $0) } ?? .main
    }
    
    private init()
    {
        // Sin elegir nada, se usa el idioma del iPhone. Si no es uno de estos cuatro, español.
        current = Bundle.main.preferredLocalizations.first.flatMap { Option(rawValue: $0) } ?? .es
    }
}

/// Traduce un texto escrito en español. Las traducciones están en Resources/Localizable.xcstrings.
func tr(_ text: String.LocalizationValue) -> String
{
    String(localized: text, bundle: AppLanguage.shared.bundle, locale: AppLanguage.shared.locale)
}
