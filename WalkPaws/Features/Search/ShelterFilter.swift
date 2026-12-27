import Foundation

enum ShelterFilter: CaseIterable
{
    case nearby
    case following
    case topRated
    case withDogs
    
    var title: String
    {
        switch self
        {
        case .nearby: "Cerca de mí"
        case .following: "Siguiendo"
        case .topRated: "Mejor valorados"
        case .withDogs: "Con perros"
        }
    }
    
    var icon: String
    {
        switch self
        {
        case .nearby: "location"
        case .following: "heart"
        case .topRated: "star"
        case .withDogs: "pawprint"
        }
    }
}
