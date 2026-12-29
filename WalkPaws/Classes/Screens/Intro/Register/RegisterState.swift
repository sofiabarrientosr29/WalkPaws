import Combine

class RegisterState: ObservableObject
{
    @Published var isShelter = false
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var email = ""
    @Published var phone = ""
    @Published var password = ""
    @Published var passwordConfirmation = ""
    @Published var isTermsAccepted = false
    @Published var isLoading = false
}
