import Combine

class ChangePasswordState: ObservableObject
{
    @Published var password = ""
    @Published var passwordConfirmation = ""
    @Published var isLoading = false
}
