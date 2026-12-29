import Foundation

/// La cuenta propia, con todos sus datos.
struct Profile: Identifiable
{
    var id = UUID()
    var firstName = ""
    var lastName = ""
    var email = ""
    var phone: String?
    var role = ""
    var createdAt: Date?
    var updatedAt: Date?
    var avatarPath: String?
    var walksPublic = false
    var bio: String?
    var city: String?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Profile
    {
        var profile = Profile()
        
        profile.id = UUID(params["id"] as? String) ?? profile.id
        profile.firstName = params["first_name"] as? String ?? ""
        profile.lastName = params["last_name"] as? String ?? ""
        profile.email = params["email"] as? String ?? ""
        profile.phone = params["phone"] as? String
        profile.role = params["role"] as? String ?? ""
        profile.createdAt = (params["created_at"] as? String)?.toDate()
        profile.updatedAt = (params["updated_at"] as? String)?.toDate()
        profile.avatarPath = params["avatar_path"] as? String
        profile.walksPublic = params["walks_public"] as? Bool ?? false
        profile.bio = params["bio"] as? String
        profile.city = params["city"] as? String
        
        return profile
    }
    
    static func mappingArray(_ params: [Params]) -> [Profile]
    {
        params.map { Profile.mapping($0) }
    }
    
    
    // MARK: - Others
    var name: String { "\(firstName) \(lastName)" }
}
