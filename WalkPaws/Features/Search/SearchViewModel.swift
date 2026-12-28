import Foundation
import Observation

enum SearchType: Hashable
{
    case shelters
    case dogs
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
    
    var filters = ShelterFilters()
    let location = LocationProvider()
    
    private(set) var shelters: [Shelter] = []
    private(set) var dogs: [Dog] = []
    var dogFilters = DogFilters()
    private(set) var profiles: [PublicProfile] = []
    private(set) var avatarURLs: [String: URL] = [:]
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
        switch query.type
        {
        case .shelters: tr("Buscar refugios...")
        case .dogs: tr("Buscar perros...")
        case .users: tr("Buscar usuarios...")
        }
    }
    
    var isEmpty: Bool
    {
        switch query.type
        {
        case .shelters: visibleShelters.isEmpty
        case .dogs: visibleDogs.isEmpty
        case .users: profiles.isEmpty
        }
    }
    
    // MARK: - Filters
    var hasFilters: Bool
    {
        switch query.type
        {
        case .shelters: !filters.isEmpty
        case .dogs: !dogFilters.isEmpty
        case .users: false
        }
    }
    
    var cities: [String]
    {
        // La ciudad elegida se mantiene en la lista aunque la búsqueda actual no la incluya.
        Set(shelters.map(\.city) + [filters.city].compactMap { $0 }).sorted()
    }
    
    var dogCities: [String] { Set(dogs.compactMap { $0.shelter?.city }).sorted() }
    
    var visibleDogs: [Dog]
    {
        let text = query.text.trimmed
        return dogs.filter
        {
            dog in
            dogFilters.matches(dog) && (text.isEmpty || [dog.name, dog.breed, dog.shelter?.name ?? ""].contains { $0.localizedStandardContains(text) })
        }
    }
    
    var visibleShelters: [Shelter] { filters.apply(to: shelters, distance: location.distance) }
    
    func clearFilters()
    {
        filters = ShelterFilters()
        dogFilters = DogFilters()
    }
    
    /// Abre el buscador desde otra pantalla, empezando de cero.
    func open(_ type: SearchType, filter: ShelterFilter?)
    {
        query = Query(type: type)
        clearFilters()
        
        if let filter
        {
            filters.toggle(filter)
            if filter == .nearby { location.request() }
        }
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
                
            case .dogs:
                // Se descargan todos y se filtran en el móvil.
                let result = try await DogRequest.shared.getAllDogs()
                try Task.checkCancellation()
                dogs = result
                
            case .users:
                let result = text.isEmpty ? try await ProfileRequest.shared.getProfiles() : try await ProfileRequest.shared.searchProfiles(text)
                try Task.checkCancellation()
                profiles = result
            }
            
            isLoading = false
            
            // Las fotos llegan después: mientras tanto se ve la inicial.
            if query.type == .users, let urls = try? await PostRequest.shared.getAvatarURLs(profiles.compactMap(\.avatar_path))
            {
                avatarURLs.merge(urls) { $1 }
            }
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
