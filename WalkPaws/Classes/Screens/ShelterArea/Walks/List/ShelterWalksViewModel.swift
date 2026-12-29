import Combine
import Foundation

class ShelterWalksViewModel: ShelterSectionViewModel
{
    @Published var state = ShelterWalksState()
    
    
    // MARK: - Methods
    func openAgenda()
    {
        push(ShelterAgendaScreen())
    }
}
