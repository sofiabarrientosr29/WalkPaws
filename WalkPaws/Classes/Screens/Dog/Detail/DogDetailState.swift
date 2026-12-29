import Combine
import Foundation

@MainActor
class DogDetailState: ObservableObject
{
    @Published var dog = Dog()
    @Published var shelter = Shelter()
    @Published var rating: Double?
    @Published var hasWalked = false
    @Published var isFavorite = false
    @Published var payout: OperationPayout?
    /// Foto que se está viendo.
    @Published var page = 0
    
    let manager = WalkManager.shared
    let session = AppSingleton.shared
}
