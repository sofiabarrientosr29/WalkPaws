import Foundation

/// Pestañas del historial en el perfil propio.
enum ProfileTab: CaseIterable
{
    case walks, favorites, achievements, donations
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .walks: .myWalks
        case .favorites: .favourites
        case .achievements: .achievements
        case .donations: .donations
        }
    }
    
    var icon: String
    {
        switch self
        {
        case .walks: "pawprint.fill"
        case .favorites: "heart.fill"
        case .achievements: "medal.fill"
        case .donations: "gift.fill"
        }
    }
}
