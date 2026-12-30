import Foundation

/// Qué lista de cuentas se abre.
enum FollowKind: String
{
    case followers, following, blocked
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .followers: .followers
        case .following: .followedPeople
        case .blocked: .blockedAccounts
        }
    }
    
    /// Lo que se dice cuando no hay nadie.
    var emptyMessage: LocalizedStringResource
    {
        switch self
        {
        case .followers: .followersWillAppear
        case .following: .followedWillAppear
        case .blocked: .nobodyBlocked
        }
    }
}
