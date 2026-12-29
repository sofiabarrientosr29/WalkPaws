import Combine
import Foundation

class MyShelterViewModel: ShelterSectionViewModel
{
    // MARK: - Methods
    func edit()
    {
        guard let shelter = ShelterManager.shared.shelter else { return }
        push(EditShelterScreen(shelter: shelter))
    }
}
