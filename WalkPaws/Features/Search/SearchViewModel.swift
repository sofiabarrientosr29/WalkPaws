import Foundation
import Observation

enum SearchType: Hashable
{
    case shelters
    case users
}

@Observable
final class SearchViewModel
{
    /// Cambia cuando hay que lanzar una búsqueda nueva.
    struct Query: Hashable
    {
        var type: SearchType = .shelters
        var text = ""
    }
    
    var query = Query()
    
    private(set) var filters: Set<ShelterFilter> = []
    var city: String?
    let location = LocationProvider()
    
    private(set) var shelters: [Shelter] = []
    private(set) var profiles: [PublicProfile] = []
    private(set) var followingIds: Set<UUID> = []
    private(set) var loadingFollowIds: Set<UUID> = []
    private(set) var currentUserId: UUID?
    private(set) var isLoading = false
    private(set) var hasError = false
    
    init(shelters: [Shelter] = [], profiles: [PublicProfile] = [])
    {
        self.shelters = shelters
        self.profiles = profiles
    }
    
    var placeholder: String
    {
        query.type == .shelters ? "Buscar refugios..." : "Buscar usuarios..."
    }
    
    var isEmpty: Bool
    {
        query.type == .shelters ? visibleShelters.isEmpty : profiles.isEmpty
    }
    
    // MARK: - Filters
    var hasFilters: Bool { !filters.isEmpty || city != nil }
    
    var cities: [String]
    {
        // La ciudad elegida se mantiene en la lista aunque la búsqueda actual no la incluya.
        Set(shelters.map(\.city) + [city].compactMap { $0 }).sorted()
    }
    
    var visibleShelters: [Shelter]
    {
        var result = shelters
        
        if let city { result = result.filter { $0.city == city } }
        if filters.contains(.following) { result = result.filter { $0.is_following ?? false } }
        if filters.contains(.withDogs) { result = result.filter { ($0.dogs_count ?? 0) > 0 } }
        
        if filters.contains(.topRated)
        {
            result = result.filter { $0.average_rating != nil }.sorted { ($0.average_rating ?? 0) > ($1.average_rating ?? 0) }
        }
        
        if filters.contains(.nearby), location.location != nil
        {
            result.sort { (location.distance(to: $0) ?? .infinity) < (location.distance(to: $1) ?? .infinity) }
        }
        
        return result
    }
    
    func toggle(_ filter: ShelterFilter)
    {
        if filters.remove(filter) == nil
        {
            filters.insert(filter)
            if filter == .nearby { location.request() }
        }
    }
    
    func clearFilters()
    {
        filters = []
        city = nil
    }
    
    /// Abre el buscador desde otra pantalla, empezando de cero.
    func open(_ type: SearchType, filter: ShelterFilter?)
    {
        query = Query(type: type)
        clearFilters()
        if let filter { toggle(filter) }
    }
    
    // MARK: - Search
    /// Se cancela sola si el usuario sigue escribiendo (ver `.task(id:)` en SearchView).
    func search() async
    {
        let query = query
        let text = query.text.trimmed
        
        isLoading = true
        hasError = false
        
        do
        {
            if !text.isEmpty { try await Task.sleep(for: .milliseconds(300)) }
            
            switch query.type
            {
            case .shelters:
                let result = text.isEmpty ? try await ShelterRequest.shared.getShelters() : try await ShelterRequest.shared.searchShelters(text)
                try Task.checkCancellation()
                shelters = result
                
            case .users:
                let result = text.isEmpty ? try await ProfileRequest.shared.getProfiles() : try await ProfileRequest.shared.searchProfiles(text)
                try Task.checkCancellation()
                profiles = result
            }
            
            isLoading = false
        }
        catch
        {
            // Si está cancelada, otra búsqueda más reciente controla el estado.
            guard !Task.isCancelled else { return }
            
            print("ERROR SEARCH:", error)
            isLoading = false
            hasError = true
        }
    }
    
    // MARK: - Follows
    func loadFollowing() async
    {
        do
        {
            currentUserId = try await AuthRequest.shared.currentUserId()
            followingIds = try await ProfileRequest.shared.getFollowingIds()
        }
        catch
        {
            print("ERROR LOAD USER FOLLOWS:", error)
        }
    }
    
    func toggleFollow(_ profile: PublicProfile) async
    {
        let id = profile.id
        guard let currentUserId, id != currentUserId, !loadingFollowIds.contains(id) else { return }
        
        loadingFollowIds.insert(id)
        defer { loadingFollowIds.remove(id) }
        
        do
        {
            if followingIds.contains(id)
            {
                try await ProfileRequest.shared.unfollowUser(id)
                followingIds.remove(id)
            }
            else
            {
                try await ProfileRequest.shared.followUser(id)
                followingIds.insert(id)
            }
        }
        catch
        {
            print("ERROR FOLLOW USER:", error)
        }
    }
    
    func toggleFollow(_ shelter: Shelter) async
    {
        let id = shelter.id
        let shouldFollow = !(shelter.is_following ?? false)
        guard !loadingFollowIds.contains(id) else { return }
        
        loadingFollowIds.insert(id)
        defer { loadingFollowIds.remove(id) }
        
        do
        {
            if shouldFollow { try await ShelterRequest.shared.followShelter(id) }
            else { try await ShelterRequest.shared.unfollowShelter(id) }
            
            if let index = shelters.firstIndex(where: { $0.id == id })
            {
                shelters[index].is_following = shouldFollow
            }
        }
        catch
        {
            print("ERROR FOLLOW SHELTER:", error)
        }
    }
}
