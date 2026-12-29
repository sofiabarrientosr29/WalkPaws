import Combine
import Foundation

class CodeViewModel: BaseViewModel
{
    @Published var state = CodeState()
    
    let request = AuthRequest()
    
    
    // MARK: - Init
    init(email: String)
    {
        super.init()
        state.email = email
    }
    
    
    // MARK: - Methods
    func verify()
    {
        guard state.code.count == CodeField.length else
        {
            showAlert(title: .incompleteCode, text: .enterFiveDigits)
            return
        }
        
        state.isLoading = true
        
        Task
        {
            defer { state.isLoading = false }
            
            do
            {
                try await request.verifyRecoveryCode(email: state.email, code: state.code)
                push(ChangePasswordScreen(email: state.email))
            }
            catch
            {
                showError(error, title: .incorrectCode, text: .codeNotValid)
            }
        }
    }
    
    func resend()
    {
        state.isResending = true
        
        Task
        {
            defer { state.isResending = false }
            
            do
            {
                try await request.sendRecoveryCode(email: state.email)
                showAlert(title: .codeSent, text: .newCodeSent)
            }
            catch
            {
                showError(error, title: .errorTitle, text: .emailNotSent)
            }
        }
    }
}
