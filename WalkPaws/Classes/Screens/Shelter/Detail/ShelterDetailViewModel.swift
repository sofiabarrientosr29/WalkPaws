import Combine
import Foundation

class ShelterDetailViewModel: BaseViewModel
{
    @Published var state = ShelterDetailState()
    
    let request = ShelterRequest()
    
    
    // MARK: - Init
    init(shelter: Shelter)
    {
        super.init()
        state.shelter = shelter
    }
    
    
    // MARK: - Methods
    func loadDogs() async
    {
        do
        {
            state.dogs = try await DogRequest().getDogs(shelterId: state.shelter.id)
            state.hasDogsError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasDogsError = true
        }
        
        state.isLoadingDogs = false
    }
    
    func loadFollowers() async
    {
        if let count = try? await request.getFollowers(state.shelter.id) { state.followers = count }
    }
    
    /// Para empezar a hablar hay que seguir al refugio, salvo que ya haya escrito él.
    func message()
    {
        guard state.shelter.isFollowing != true, MessageManager.shared.conversation(with: state.shelter.profileId) == nil else { return openChat(.shelter(state.shelter)) }
        showAlert(.confirm(.followToChatTitle(state.shelter.name), message: .followToChatInfo, accept: .followAndWrite) { self.toggleFollow(opensChat: true) })
    }
    
    func showOptions()
    {
        showOptions(.shelter(state.shelter))
        {
            self.state.shelter.isFollowing = false
            Task { await self.loadFollowers() }
        }
    }
    
    func unblock()
    {
        unblock(.shelter(state.shelter))
    }
    
    func openFollowers()
    {
        openFollows(state.shelter.profileId, .followers)
    }
    
    func toggleFollow()
    {
        toggleFollow(opensChat: false)
    }
    
    private func toggleFollow(opensChat: Bool)
    {
        let shouldFollow = !(state.shelter.isFollowing ?? false)
        state.isUpdatingFollow = true
        
        Task
        {
            defer { state.isUpdatingFollow = false }
            
            do
            {
                if shouldFollow { try await request.followShelter(state.shelter.id) }
                else { try await request.unfollowShelter(state.shelter.id) }
                
                state.shelter.isFollowing = shouldFollow
                await loadFollowers()
                if opensChat { openChat(.shelter(state.shelter)) }
            }
            catch
            {
                showError(error, title: .errorTitle, text: .updateFailed)
            }
        }
    }
    
    func updateRating(_ reviews: [Review])
    {
        state.shelter.reviewsCount = reviews.count
        state.shelter.averageRating = reviews.isEmpty ? nil : Double(reviews.map(\.rating).reduce(0, +)) / Double(reviews.count)
    }
    
    func proposeVisit()
    {
        push(VisitEditorScreen(shelter: state.shelter))
    }
    
    func open(_ dog: Dog)
    {
        openDog(dog, state.shelter)
    }
}
