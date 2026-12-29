import Foundation
import Observation

/// Idioma de la app. Las pantallas se actualizan solas al cambiarlo.
@Observable
final class LanguageManager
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
    
    static let shared = LanguageManager()
    
    var current: Option
    {
        didSet
        {
            // iOS lo lee al abrir la app: así también cambian el selector de fotos y los permisos.
            UserDefaults.standard.set([current.rawValue], forKey: Keys.languages)
        }
    }
    
    var locale: Locale { Locale(identifier: current.rawValue) }
    
    private init()
    {
        // Sin elegir nada, se usa el idioma del iPhone. Si no es uno de estos cuatro, español.
        current = Bundle.main.preferredLocalizations.first.flatMap { Option(rawValue: $0) } ?? .es
    }
}
