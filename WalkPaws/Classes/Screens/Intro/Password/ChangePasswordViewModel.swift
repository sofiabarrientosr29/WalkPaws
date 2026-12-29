import Combine
import Foundation

class ChangePasswordViewModel: BaseViewModel
{
    @Published var state = ChangePasswordState()
    
    let request = AuthRequest()
    private let email: String
    
    
    // MARK: - Init
    init(email: String)
    {
        self.email = email
        super.init()
    }
    
    
    // MARK: - Methods
    func save()
    {
        let password = state.password.trimmed
        let confirmation = state.passwordConfirmation.trimmed
        
        guard !password.isEmpty, !confirmation.isEmpty else
        {
            showAlert(title: .missingInformation, text: .fillAllFields)
            return
        }
        
        guard password == confirmation else
        {
            showAlert(title: .passwordsDontMatch, text: .passwordsDontMatchInfo)
            return
        }
        
        state.isLoading = true
        
        Task
        {
            defer { state.isLoading = false }
            
            do
            {
                try await request.changePassword(email: email, newPassword: password)
                
                showAlert(title: .passwordChanged, text: .passwordChangedInfo, onAccept: { self.push(LoginScreen(), remove: .max) })
            }
            catch
            {
                showError(error, title: .errorTitle, text: .passwordNotChanged)
            }
        }
    }
}
