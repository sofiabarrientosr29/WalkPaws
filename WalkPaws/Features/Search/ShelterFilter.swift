import Foundation

enum ShelterFilter
{
    case nearby
    case close
    case following
    case topRated
    case withDogs
    
    var title: String
    {
        switch self
        {
        case .nearby: tr("Cerca de mí")
        case .close: tr("A menos de 25 km")
        case .following: tr("Siguiendo")
        case .topRated: tr("Mejor valorados")
        case .withDogs: tr("Con perros")
        }
    }
    
    var icon: String
    {
        switch self
        {
        case .nearby, .close: "location"
        case .following: "heart"
        case .topRated: "star"
        case .withDogs: "pawprint"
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
        if options.contains(.following) { result = result.filter { $0.is_following ?? false } }
        if options.contains(.withDogs) { result = result.filter { ($0.dogs_count ?? 0) > 0 } }
        if options.contains(.close) { result = result.filter { (distance($0) ?? 0) <= 25_000 } }
        
        if options.contains(.topRated)
        {
            result = result.filter { $0.average_rating != nil }.sorted { ($0.average_rating ?? 0) > ($1.average_rating ?? 0) }
        }
        
        if options.contains(.nearby)
        {
            result.sort { (distance($0) ?? .infinity) < (distance($1) ?? .infinity) }
        }
        
        return result
    }
}
