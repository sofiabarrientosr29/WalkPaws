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
    
    func toggleFollow()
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
