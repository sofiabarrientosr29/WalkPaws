import Combine
import Foundation

class ShelterInfoViewModel: BaseViewModel
{
    @Published var state = ShelterInfoState()
    
    
    // MARK: - Methods
    func next()
    {
        guard state.isConfirmed else
        {
            showAlert(.confirm(.areYouAShelter, message: .markBoxToContinue, accept: .wantToWalkDogs, action: registerUser))
            return
        }
        
        push(RegisterScreen(isShelter: true))
    }
    
    func registerUser()
    {
        push(RegisterScreen(isShelter: false), remove: .max)
    }
}
