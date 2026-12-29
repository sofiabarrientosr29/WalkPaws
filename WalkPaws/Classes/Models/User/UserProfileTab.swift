import Foundation

/// Pestañas del perfil de otra persona.
enum UserProfileTab: CaseIterable
{
    case posts, reviews, walks
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .posts: .posts
        case .reviews: .reviews
        case .walks: .walks
        }
    }
}
