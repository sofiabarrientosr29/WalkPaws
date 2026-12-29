import Combine
import Foundation

@MainActor
class ManagedDogState: ObservableObject
{
    @Published var dogId = UUID()
    @Published var isWorking = false
    
    let store = ShelterManager.shared
}
