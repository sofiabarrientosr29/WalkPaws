import Combine
import Foundation

class RegisterViewModel: BaseViewModel
{
    @Published var state = RegisterState()
    
    let request = AuthRequest()
    
    
    // MARK: - Init
    init(isShelter: Bool)
    {
        super.init()
        state.isShelter = isShelter
    }
    
    
    // MARK: - Methods
    func register()
    {
        let fields = [state.firstName, state.lastName, state.email, state.phone, state.password, state.passwordConfirmation].map(\.trimmed)
        
        guard !fields.contains("") else
        {
            showAlert(title: .missingInformation, text: .fillAllFields)
            return
        }
        
        guard state.isTermsAccepted else
        {
            showAlert(title: .privacyPolicyTitle, text: .mustAcceptPrivacy)
            return
        }
        
        guard EmailValidator.isValid(state.email.trimmed) else
        {
            showAlert(title: .invalidEmail, text: .enterValidEmail)
            return
        }
        
        guard state.password.trimmed == state.passwordConfirmation.trimmed else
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
                let hasSession = try await request.register(
                    firstName: state.firstName.trimmed,
                    lastName: state.lastName.trimmed,
                    email: state.email.trimmed.lowercased(),
                    phone: state.phone.trimmed,
                    password: state.password.trimmed,
                    asShelter: state.isShelter
                )
                
                if hasSession { await AppSingleton.shared.refresh() }
                else
                {
                    showAlert(.confirm(
                        .youreSignedUp,
                        message: state.isShelter ? .confirmEmailForShelter : .confirmEmailToEnter,
                        accept: .gotIt,
                        action: { self.push(LoginScreen(), remove: .max) }
                    ))
                }
            }
            catch
            {
                showError(error, title: .signUpError)
            }
        }
    }
}
