import Foundation

/// Quién sigue a quién.
struct ProfileFollow
{
    var followerId = UUID()
    var followingId = UUID()
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ProfileFollow
    {
        var follow = ProfileFollow()
        
        follow.followerId = UUID(params["follower_id"] as? String) ?? follow.followerId
        follow.followingId = UUID(params["following_id"] as? String) ?? follow.followingId
        
        return follow
    }
    
    static func mappingArray(_ params: [Params]) -> [ProfileFollow]
    {
        params.map { ProfileFollow.mapping($0) }
    }
}
