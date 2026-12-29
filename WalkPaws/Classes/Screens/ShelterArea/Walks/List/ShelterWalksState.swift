import Combine
import Foundation

@MainActor
class ShelterWalksState: ObservableObject
{
    @Published var dogId: UUID?
    
    let store = ShelterManager.shared
    let visits = VisitManager.shared
    
    
    // MARK: - Others
    var walks: [ShelterWalk] { store.walks.filter { dogId == nil || $0.dogId == dogId } }
}
