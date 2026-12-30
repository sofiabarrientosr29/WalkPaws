import Combine
import Foundation

class ShelterPickerViewModel: BaseViewModel
{
    
    private let onSelect: (Shelter) -> Void
    
    
    // MARK: - Init
    init(onSelect: @escaping (Shelter) -> Void)
    {
        self.onSelect = onSelect
        super.init()
    }
    
    
    // MARK: - Methods
    /// A un refugio bloqueado no se le proponen visitas.
    func select(_ shelter: Shelter)
    {
        guard !MessageManager.shared.blockedIds.contains(shelter.profileId) else
        {
            return showAlert(title: .shelterIsBlocked, text: .unblockToVisit)
        }
        
        onSelect(shelter)
        pop()
    }
}
