import Combine

class LoginState: ObservableObject
{
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
}
