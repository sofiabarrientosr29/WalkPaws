import Combine
import Foundation

@MainActor
class ManagedDogsState: ObservableObject
{
    @Published var filter = ManagedDogFilter.all
    
    let store = ShelterManager.shared
    
    
    // MARK: - Others
    var dogs: [Dog]
    {
        switch filter
        {
        case .all: store.dogs
        case .waiting: store.waitingDogs
        case .operation: store.dogs.filter { $0.operationCost != nil }
        case .resting: store.dogs.filter { $0.status != .available }
        }
    }
}
