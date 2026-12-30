import Combine
import Foundation

@MainActor
class ShelterDetailState: ObservableObject
{
    @Published var shelter = Shelter()
    @Published var dogs: [Dog] = []
    @Published var followers: Int?
    @Published var isLoadingDogs = true
    @Published var hasDogsError = false
    @Published var isUpdatingFollow = false
    
    let session = AppSingleton.shared
    
    
    // MARK: - Others
    var isMine: Bool { ShelterManager.shared.shelter?.id == shelter.id }
    var isBlocked: Bool { MessageManager.shared.blockedIds.contains(shelter.profileId) }
    
    /// Los de todos sus perros.
    var walksCount: Int? { isLoadingDogs || hasDogsError ? nil : dogs.reduce(0) { $0 + $1.walksCount } }
}
