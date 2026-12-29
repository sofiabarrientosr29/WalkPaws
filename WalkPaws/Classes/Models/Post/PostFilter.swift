import Foundation

enum PostFilter: CaseIterable
{
    case all
    case following
    case mine
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .all: .allFeminine
        case .following: .following
        case .mine: .myPosts
        }
    }
}
