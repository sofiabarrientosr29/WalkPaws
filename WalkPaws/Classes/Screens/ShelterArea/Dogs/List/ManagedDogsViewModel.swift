import Combine
import Foundation

class ManagedDogsViewModel: ShelterSectionViewModel
{
    @Published var state = ManagedDogsState()
    
    
    // MARK: - Methods
    func addDog()
    {
        push(DogEditorScreen(dog: nil))
    }
}
