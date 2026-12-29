import Combine
import Foundation

class RecoverViewModel: BaseViewModel
{
    @Published var state = RecoverState()
    
    let request = AuthRequest()
    
    
    // MARK: - Init
    init(email: String)
    {
        super.init()
        state.email = email
    }
    
    
    // MARK: - Methods
    func sendCode()
    {
        let email = state.email.trimmed.lowercased()
        
        guard !email.isEmpty else
        {
            showAlert(title: .missingInformation, text: .pleaseEnterYourEmail)
            return
        }
        
        guard EmailValidator.isValid(email) else
        {
            showAlert(title: .invalidEmail, text: .enterValidEmail)
            return
        }
        
        state.isLoading = true
        
        Task
        {
            defer { state.isLoading = false }
            
            do
            {
                try await request.sendRecoveryCode(email: email)
                push(CodeScreen(email: email))
            }
            catch
            {
                showError(error, title: .errorTitle, text: .emailNotSent)
            }
        }
    }
}
