import Combine
import Foundation

@MainActor
class ShelterDonationsState: ObservableObject
{
    /// La operación que se está cobrando.
    @Published var collecting: UUID?
    
    let store = ShelterManager.shared
}
