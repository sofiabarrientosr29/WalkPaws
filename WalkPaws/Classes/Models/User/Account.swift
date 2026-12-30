import Foundation

/// Una persona o un refugio, con su foto lista para enseñar.
struct Account: Identifiable
{
    /// El de su perfil, también en los refugios.
    var id = UUID()
    var author: Author?
    var avatarURL: URL?
    
    
    // MARK: - Others
    var name: String { author?.name ?? tr(.walkpawsUser) }
    var isShelter: Bool { author?.isShelter == true }
    
    var city: String?
    {
        switch author
        {
        case .user(let profile): profile.city
        case .shelter(let shelter): shelter.city
        case nil: nil
        }
    }
    
    static func shelter(_ shelter: Shelter) -> Account
    {
        Account(id: shelter.profileId, author: .shelter(shelter), avatarURL: shelter.profileImageUrl.flatMap(URL.init(string:)))
    }
}
