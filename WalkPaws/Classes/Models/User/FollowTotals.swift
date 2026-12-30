import Foundation

/// Cuántos seguidores tiene una cuenta, a cuántas sigue y cuánto ha publicado.
struct FollowTotals
{
    var followers = 0
    var following = 0
    var posts = 0
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> FollowTotals
    {
        var totals = FollowTotals()
        
        totals.followers = params["followers"] as? Int ?? 0
        totals.following = params["following"] as? Int ?? 0
        totals.posts = params["posts"] as? Int ?? 0
        
        return totals
    }
    
    static func mappingArray(_ params: [Params]) -> [FollowTotals]
    {
        params.map { FollowTotals.mapping($0) }
    }
}
