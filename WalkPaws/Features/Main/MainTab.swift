import Foundation

enum MainTab: CaseIterable
{
    case home
    case search
    case walk
    case social
    case profile
    
    var title: String
    {
        switch self
        {
        case .home: "Inicio"
        case .search: "Buscar"
        case .walk: "Pasear"
        case .social: "Social"
        case .profile: "Perfil"
        }
    }
    
    func icon(isSelected: Bool) -> String
    {
        let name = switch self
        {
        case .home: "icn_home"
        case .search: "icn_search"
        case .walk: "icn_dog"
        case .social: "icn_image"
        case .profile: "icn_profile"
        }
        
        return isSelected ? name : name + "_off"
    }
}
