import Foundation

/// Pantallas que se abren desde muchos sitios.
extension BaseViewModel
{
    func openDog(_ dog: Dog?, _ shelter: Shelter?)
    {
        guard let dog, let shelter else { return }
        push(DogDetailScreen(dog: dog, shelter: shelter))
    }
    
    /// Perros que ya vienen con su refugio.
    func openDog(_ dog: Dog)
    {
        openDog(dog, dog.shelter)
    }
    
    func openShelter(_ shelter: Shelter)
    {
        push(ShelterDetailScreen(shelter: shelter))
    }
    
    func openProfile(_ profile: PublicProfile)
    {
        push(UserProfileScreen(profile: profile))
    }
    
    func openAuthor(_ author: Author)
    {
        switch author
        {
        case .user(let profile): openProfile(profile)
        case .shelter(let shelter): openShelter(shelter)
        }
    }
    
    func openVisit(_ visit: Visit)
    {
        push(VisitDetailScreen(visit: visit))
    }
    
    func openManagedDog(_ dog: Dog)
    {
        push(ManagedDogScreen(dogId: dog.id))
    }
    
    func openDonations()
    {
        push(ShelterDonationsScreen())
    }
}


// MARK: - Session
extension BaseViewModel
{
    func confirmLogout()
    {
        guard WalkManager.shared.active == nil else
        {
            showAlert(title: .walkInProgress, text: .finishWalkBeforeLogout)
            return
        }
        
        showAlert(.confirm(.logOutQuestion, message: .canLogInAgain, accept: .logOut, isDestructive: true, action: logout))
    }
    
    private func logout()
    {
        Task
        {
            do
            {
                try await AuthRequest().logout()
                AppSingleton.shared.didLogout()
            }
            catch
            {
                showError(error, title: .errorTitle, text: .logoutFailed)
            }
        }
    }
}
