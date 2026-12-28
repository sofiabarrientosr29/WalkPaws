import SwiftUI

/// Sección de la barra inferior.
protocol TabItem: CaseIterable, Hashable where AllCases: RandomAccessCollection
{
    var title: String { get }
    func icon(isSelected: Bool) -> Image
}

enum MainTab: TabItem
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
        case .home: tr("Inicio")
        case .search: tr("Buscar")
        case .walk: tr("Pasear")
        case .social: tr("Social")
        case .profile: tr("Perfil")
        }
    }
    
    func icon(isSelected: Bool) -> Image
    {
        let name = switch self
        {
        case .home: "icn_home"
        case .search: "icn_search"
        case .walk: "icn_dog"
        case .social: "icn_image"
        case .profile: "icn_profile"
        }
        
        return Image(isSelected ? name : name + "_off")
    }
}
