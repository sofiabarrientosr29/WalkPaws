import Combine

class CodeState: ObservableObject
{
    @Published var email = ""
    @Published var code = ""
    @Published var isLoading = false
    @Published var isResending = false
}
