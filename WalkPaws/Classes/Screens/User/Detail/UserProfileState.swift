import Combine
import Foundation

@MainActor
class UserProfileState: ObservableObject
{
    @Published var profile = PublicProfile()
    @Published var tab = UserProfileTab.posts
    @Published var reviews: [UserReview] = []
    @Published var walks: [Walk] = []
    @Published var avatarURL: URL?
    @Published var currentUserId: UUID?
    @Published var isFollowing: Bool?
    @Published var counts: FollowTotals?
    @Published var isUpdatingFollow = false
    @Published var isLoading = true
    @Published var hasError = false
    
    
    // MARK: - Others
    var account: Account { Account(id: profile.id, author: .user(profile), avatarURL: avatarURL) }
    var isMe: Bool { currentUserId == profile.id }
    var isBlocked: Bool { MessageManager.shared.blockedIds.contains(profile.id) }
}
