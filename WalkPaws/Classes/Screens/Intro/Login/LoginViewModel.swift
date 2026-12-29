import Combine
import Foundation

class LoginViewModel: BaseViewModel
{
    @Published var state = LoginState()
    
    let request = AuthRequest()
    
    
    // MARK: - Methods
    func forgot()
    {
        push(RecoverScreen(email: state.email.trimmed))
    }
    
    func login()
    {
        let email = state.email.trimmed.lowercased()
        let password = state.password.trimmed
        
        guard !email.isEmpty, !password.isEmpty else
        {
            showAlert(title: .missingInformation, text: .fillAllFields)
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
                try await request.login(email: email, password: password)
                await AppSingleton.shared.refresh()
            }
            catch is URLError
            {
                showAlert(title: .noConnection, text: .serverNotReached)
            }
            catch
            {
                showError(error, title: .errorTitle, text: .incorrectEmailOrPassword)
            }
        }
    }
}
