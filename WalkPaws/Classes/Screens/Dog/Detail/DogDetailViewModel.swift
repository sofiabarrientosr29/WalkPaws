import Combine
import SwiftUI

class DogDetailViewModel: BaseViewModel
{
    @Published var state = DogDetailState()
    
    let request = DogRequest()
    
    
    // MARK: - Init
    init(dog: Dog, shelter: Shelter)
    {
        super.init()
        
        state.dog = dog
        state.shelter = shelter
    }
    
    
    // MARK: - Methods
    func donate()
    {
        push(DonatePointsScreen(dog: state.dog))
    }
    
    func toggleFavorite()
    {
        let wasFavorite = state.isFavorite
        state.isFavorite.toggle()
        
        Task
        {
            do { try await request.setFavorite(!wasFavorite, state.dog.id) }
            catch
            {
                state.isFavorite = wasFavorite
            }
        }
    }
    
    func load() async
    {
        // Al volver de donar se ve lo nuevo.
        if let fresh = try? await request.getDog(state.dog.id) { withAnimation { state.dog = fresh } }
        if state.dog.operationCollectedAt != nil { state.payout = try? await ShelterAccountRequest().getPayouts(dogId: state.dog.id).first }
        if let favorite = try? await request.isFavorite(state.dog.id) { state.isFavorite = favorite }
        state.hasWalked = ((try? await WalkRequest().getCompletedWalks(dogId: state.dog.id)) ?? []).isEmpty == false
    }
    
    func updateRating(_ reviews: [Review])
    {
        state.rating = reviews.isEmpty ? nil : Double(reviews.map(\.rating).reduce(0, +)) / Double(reviews.count)
    }
    
    func startWalk()
    {
        Task { await state.manager.start(state.dog) }
    }
    
    func openDirections()
    {
        if let url = state.shelter.directionsURL { UIApplication.shared.open(url) }
    }
}
