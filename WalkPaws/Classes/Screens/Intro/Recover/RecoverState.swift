import Combine

class RecoverState: ObservableObject
{
    @Published var email = ""
    @Published var isLoading = false
}
