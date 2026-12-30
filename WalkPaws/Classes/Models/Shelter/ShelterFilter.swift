import SwiftUI

enum ShelterFilter
{
    case nearby
    case close
    case following
    case topRated
    case withDogs
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .nearby: .nearMe
        case .close: .within25Km
        case .following: .following
        case .topRated: .topRated
        case .withDogs: .withDogs
        }
    }
    
    var icon: ImageResource
    {
        switch self
        {
        case .nearby, .close: .icnNavigate
        case .following: .icnHeart
        case .topRated: .icnStarLine
        case .withDogs: .icnPaw
        }
    }
}

/// Los filtros elegidos. Los comparten el buscador y la pantalla de Pasear.
struct ShelterFilters: Equatable
{
    var options: Set<ShelterFilter> = []
    var city: String?
    
    var isEmpty: Bool { options.isEmpty && city == nil }
    
    mutating func toggle(_ option: ShelterFilter)
    {
        if options.remove(option) == nil { options.insert(option) }
    }
    
    /// `distance` devuelve nil mientras no se sabe dónde está el usuario.
    func apply(to shelters: [Shelter], distance: (Shelter) -> Double?) -> [Shelter]
    {
        var result = shelters
        
        if let city { result = result.filter { $0.city == city } }
        if options.contains(.following) { result = result.filter { $0.isFollowing ?? false } }
        if options.contains(.withDogs) { result = result.filter { ($0.dogsCount ?? 0) > 0 } }
        if options.contains(.close) { result = result.filter { (distance($0) ?? 0) <= 25_000 } }
        
        if options.contains(.topRated)
        {
            result = result.filter { $0.averageRating != nil }.sorted { ($0.averageRating ?? 0) > ($1.averageRating ?? 0) }
        }
        
        if options.contains(.nearby)
        {
            result.sort { (distance($0) ?? .infinity) < (distance($1) ?? .infinity) }
        }
        
        return result
    }
}
