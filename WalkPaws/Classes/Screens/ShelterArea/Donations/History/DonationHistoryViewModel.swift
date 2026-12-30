import Combine
import Foundation

class DonationHistoryViewModel: BaseViewModel
{
    @Published var state = DonationHistoryState()
    
    
    // MARK: - Init
    init(dogId: UUID?)
    {
        super.init()
        state.dogId = dogId
        if dogId != nil { state.sort = .donors }
    }
    
    
    // MARK: - Methods
    func load() async
    {
        await ShelterManager.shared.load()
    }
}
