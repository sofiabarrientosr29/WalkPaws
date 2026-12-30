import Combine
import Foundation

class WalkDetailViewModel: BaseViewModel
{
    @Published var state = WalkDetailState()
    
    
    // MARK: - Init
    init(walk: Walk, walker: PublicProfile?, isOngoing: Bool)
    {
        super.init()
        state.walk = walk
        state.walker = walker
        state.isOngoing = isOngoing
        state.avatarURL = ShelterManager.shared.avatarURL(of: walker)
    }
    
    
    // MARK: - Methods
    func loadRoute() async
    {
        do
        {
            state.route = try await WalkRequest().getRoute(state.walk.id).coordinates
            state.hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = state.route == nil
        }
    }
    
    /// El refugio abre la ficha con la que gestiona a su perro.
    func openDog()
    {
        guard let dog = state.walk.dog else { return }
        
        if AppSingleton.shared.isShelter, dog.archivedAt == nil { openManagedDog(dog) }
        else { openDog(dog, state.walk.shelter) }
    }
}
