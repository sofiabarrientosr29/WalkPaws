import Combine
import Foundation

class SearchViewModel: BaseViewModel
{
    @Published var state = SearchState()
    
    
    // MARK: - Methods
    /// Abre el buscador desde otra pantalla, empezando de cero.
    func open(_ type: SearchType, filter: ShelterFilter?)
    {
        state.query = SearchQuery(type: type)
        state.clearFilters()
        
        if let filter
        {
            state.filters.toggle(filter)
            if filter == .nearby { state.location.request() }
        }
    }
    
    // MARK: - Search
    /// Se cancela sola si el usuario sigue escribiendo (ver `.task(id:)` en SearchView).
    func search() async
    {
        let query = state.query
        let text = query.text.trimmed
        
        state.isLoading = true
        state.hasError = false
        
        do
        {
            if !text.isEmpty { try await Task.sleep(for: .milliseconds(300)) }
            
            switch query.type
            {
            case .shelters:
                let result = text.isEmpty ? try await ShelterRequest().getShelters() : try await ShelterRequest().searchShelters(text)
                try Task.checkCancellation()
                state.shelters = result
                
            case .dogs:
                // Se descargan todos y se filtran en el móvil.
                let result = try await DogRequest().getAllDogs()
                try Task.checkCancellation()
                state.dogs = result
                
            case .users:
                let result = text.isEmpty ? try await ProfileRequest().getProfiles() : try await ProfileRequest().searchProfiles(text)
                try Task.checkCancellation()
                state.profiles = result
            }
            
            state.isLoading = false
            
            // Las fotos llegan después: mientras tanto se ve la inicial.
            if query.type == .users, let urls = try? await PostRequest().getAvatarURLs(state.profiles.compactMap(\.avatarPath))
            {
                state.avatarURLs.merge(urls) { $1 }
            }
        }
        catch
        {
            // Si está cancelada, otra búsqueda más reciente controla el estado.
            guard !Task.isCancelled else { return }
            
            state.isLoading = false
            state.hasError = true
        }
    }
    
    // MARK: - Follows
    func loadFollowing() async
    {
        do
        {
            state.currentUserId = try await AuthRequest().getUserId()
            state.followingIds = try await ProfileRequest().getFollowingIds()
        }
        catch
        {
        }
    }
    
    func toggleFollow(_ profile: PublicProfile) async
    {
        let id = profile.id
        guard let currentUserId = state.currentUserId, id != currentUserId, !state.loadingFollowIds.contains(id) else { return }
        
        state.loadingFollowIds.insert(id)
        defer { state.loadingFollowIds.remove(id) }
        
        do
        {
            if state.followingIds.contains(id)
            {
                try await ProfileRequest().unfollowUser(id)
                state.followingIds.remove(id)
            }
            else
            {
                try await ProfileRequest().followUser(id)
                state.followingIds.insert(id)
            }
        }
        catch
        {
        }
    }
    
    func toggleFollow(_ shelter: Shelter) async
    {
        let id = shelter.id
        let shouldFollow = !(shelter.isFollowing ?? false)
        guard !state.loadingFollowIds.contains(id) else { return }
        
        state.loadingFollowIds.insert(id)
        defer { state.loadingFollowIds.remove(id) }
        
        do
        {
            if shouldFollow { try await ShelterRequest().followShelter(id) }
            else { try await ShelterRequest().unfollowShelter(id) }
            
            if let index = state.shelters.firstIndex(where: { $0.id == id })
            {
                state.shelters[index].isFollowing = shouldFollow
            }
        }
        catch
        {
        }
    }
    
    func follow(_ shelter: Shelter)
    {
        Task { await toggleFollow(shelter) }
    }
    
    func follow(_ profile: PublicProfile)
    {
        Task { await toggleFollow(profile) }
    }
}
