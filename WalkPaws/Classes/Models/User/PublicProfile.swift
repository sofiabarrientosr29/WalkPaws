import Foundation

/// Lo único que se ve de otras personas: nombre y foto. Nada de email ni teléfono.
struct PublicProfile: Identifiable
{
    var id = UUID()
    var firstName = ""
    var lastName = ""
    var avatarPath: String?
    var walksPublic = false
    var bio: String?
    var city: String?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> PublicProfile
    {
        var profile = PublicProfile()
        
        profile.id = UUID(params["id"] as? String) ?? profile.id
        profile.firstName = params["first_name"] as? String ?? ""
        profile.lastName = params["last_name"] as? String ?? ""
        profile.avatarPath = params["avatar_path"] as? String
        profile.walksPublic = params["walks_public"] as? Bool ?? false
        profile.bio = params["bio"] as? String
        profile.city = params["city"] as? String
        
        return profile
    }
    
    static func mappingArray(_ params: [Params]) -> [PublicProfile]
    {
        params.map { PublicProfile.mapping($0) }
    }
    
    
    // MARK: - Others
    var name: String { "\(firstName) \(lastName)" }
}
