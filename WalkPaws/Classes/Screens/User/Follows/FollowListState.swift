import Combine
import Foundation

class FollowListState: ObservableObject
{
    @Published var kind = FollowKind.followers
    @Published var profiles: [PublicProfile]?
    @Published var avatarURLs: [String: URL] = [:]
    @Published var hasError = false
}
