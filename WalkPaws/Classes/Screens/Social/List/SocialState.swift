import Combine
import Foundation

class SocialState: ObservableObject
{
    @Published var filter: PostFilter = .all
    @Published var posts: [Post] = []
    @Published var authors: [UUID: Author] = [:]
    @Published var likedIds: Set<UUID> = []
    @Published var photoURLs: [String: URL] = [:]
    @Published var avatarURLs: [String: URL] = [:]
    @Published var currentUserId: UUID?
    @Published var isLoading = true
    @Published var hasError = false
    @Published var hasMore = false
    
    
    // MARK: - Others
    func avatarURL(of author: Author?) -> URL?
    {
        switch author
        {
        case .user(let profile): profile.avatarPath.flatMap { avatarURLs[$0] }
        case .shelter(let shelter): shelter.profileImageUrl.flatMap(URL.init(string:))
        case nil: nil
        }
    }
    
    func photoURLs(of post: Post) -> [URL]
    {
        post.photoPaths.compactMap { photoURLs[$0] }
    }
}
