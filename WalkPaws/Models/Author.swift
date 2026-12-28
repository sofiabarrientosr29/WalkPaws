import Foundation

/// Quien publica o comenta: una persona o un refugio.
nonisolated enum Author
{
    case user(PublicProfile)
    case shelter(Shelter)
    
    var name: String
    {
        switch self
        {
        case .user(let profile): profile.name
        case .shelter(let shelter): shelter.name
        }
    }
    
    var isShelter: Bool
    {
        if case .shelter = self { true } else { false }
    }
}
