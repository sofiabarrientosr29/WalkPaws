import Combine
import Foundation

@MainActor
class SearchState: ObservableObject
{
    @Published var query = SearchQuery()
    @Published var filters = ShelterFilters()
    let location = LocationManager()
    @Published var shelters: [Shelter] = []
    @Published var dogs: [Dog] = []
    @Published var dogFilters = DogFilters()
    @Published var profiles: [PublicProfile] = []
    @Published var avatarURLs: [String: URL] = [:]
    @Published var followingIds: Set<UUID> = []
    @Published var loadingFollowIds: Set<UUID> = []
    @Published var currentUserId: UUID?
    @Published var isLoading = false
    @Published var hasError = false
    
    
    // MARK: - Others
    var placeholder: LocalizedStringResource
    {
        switch query.type
        {
        case .shelters: .searchShelters
        case .dogs: .searchDogs
        case .users: .searchUsers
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
}
