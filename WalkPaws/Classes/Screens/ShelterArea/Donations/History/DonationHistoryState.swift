import Combine
import Foundation

@MainActor
class DonationHistoryState: ObservableObject
{
    /// Sin perro salen las donaciones de todos.
    @Published var dogId: UUID?
    @Published var sort = DonationSort.newest
    
    let store = ShelterManager.shared
    
    
    // MARK: - Others
    var dog: Dog? { dogId.flatMap(store.dog) }
    
    private var all: [ShelterDonation] { store.donations.filter { dogId == nil || $0.dogId == dogId } }
    
    var donors: [Donor] { Donor.ranking(all) }
    
    var donations: [ShelterDonation]
    {
        switch sort
        {
        case .newest, .donors: all.sorted { $0.createdAt > $1.createdAt }
        case .oldest: all.sorted { $0.createdAt < $1.createdAt }
        case .highest: all.sorted { ($0.points, $0.createdAt) > ($1.points, $1.createdAt) }
        case .lowest: all.sorted { ($1.points, $0.createdAt) > ($0.points, $1.createdAt) }
        }
    }
}
