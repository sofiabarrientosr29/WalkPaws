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
    func select(_ shelter: Shelter)
    {
        onSelect(shelter)
        pop()
    }
}
