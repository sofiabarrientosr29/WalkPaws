class IntroViewModel: BaseViewModel
{
    // MARK: - Methods
    func registerUser() { push(RegisterScreen(isShelter: false)) }
    func registerShelter() { push(ShelterInfoScreen()) }
    func login() { push(LoginScreen()) }
}
