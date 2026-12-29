import Combine
import Foundation

@MainActor
class ShelterDetailState: ObservableObject
{
    @Published var shelter = Shelter()
    @Published var dogs: [Dog] = []
    @Published var isLoadingDogs = true
    @Published var hasDogsError = false
    @Published var isUpdatingFollow = false
    
    let session = AppSingleton.shared
}
