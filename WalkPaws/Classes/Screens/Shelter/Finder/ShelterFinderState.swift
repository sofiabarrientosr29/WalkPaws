import Combine
import MapKit
import SwiftUI

@MainActor
class ShelterFinderState: ObservableObject
{
    @Published var shelters: [Shelter] = []
    @Published var hasLoaded = false
    @Published var text = ""
    @Published var filters = ShelterFilters()
    @Published var limit = 6
    @Published var camera = MapCameraPosition.automatic
    
    let pageSize = 6
    let manager = WalkManager.shared
    
    
    // MARK: - Others
    var isSearching: Bool { !text.trimmed.isEmpty || !filters.isEmpty }
    
    var cities: [String] { Set(shelters.map(\.city)).sorted() }
    
    /// Sin ubicación no se puede filtrar por distancia, así que no se ofrece.
    var options: [ShelterFilter] { (manager.location == nil ? [] : [.close]) + [.withDogs, .following, .topRated] }
    
    /// Los que coinciden con la búsqueda y los filtros, primero los más cercanos.
    var matches: [Shelter]
    {
        let text = text.trimmed
        var result = shelters
        
        if manager.location != nil { result.sort { (manager.distance(to: $0) ?? .infinity) < (manager.distance(to: $1) ?? .infinity) } }
        if !text.isEmpty { result = result.filter { [$0.name, $0.city, $0.address].contains { $0.localizedStandardContains(text) } } }
        
        return filters.apply(to: result, distance: manager.distance)
    }
}
