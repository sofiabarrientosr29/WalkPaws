import SwiftUI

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
    
    var icon: ImageResource
    {
        switch self
        {
        case .walks: .icnPawFill
        case .favorites: .icnHeartFill
        case .achievements: .icnMedal
        case .donations: .icnGift
        }
    }
}
