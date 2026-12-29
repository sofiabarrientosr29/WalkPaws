import Combine
import Foundation

class ShelterFinderViewModel: BaseViewModel
{
    @Published var state = ShelterFinderState()
    
    let request = ShelterRequest()
    
    
    // MARK: - Methods
    func load() async
    {
        if let result = try? await request.getShelters() { state.shelters = result }
        if !Task.isCancelled { state.hasLoaded = true }
    }
}
