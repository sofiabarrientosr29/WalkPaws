import Foundation

/// Quién sigue a un refugio.
struct ShelterFollow
{
    var userId = UUID()
    var shelterId = UUID()
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> ShelterFollow
    {
        var follow = ShelterFollow()
        
        follow.userId = UUID(params["user_id"] as? String) ?? follow.userId
        follow.shelterId = UUID(params["shelter_id"] as? String) ?? follow.shelterId
        
        return follow
    }
    
    static func mappingArray(_ params: [Params]) -> [ShelterFollow]
    {
        params.map { ShelterFollow.mapping($0) }
    }
}
