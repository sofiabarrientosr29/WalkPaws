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
    
    /// Las donaciones de un perro y quién las ha hecho.
    func openDogDonations(_ dogId: UUID)
    {
        push(DonationHistoryScreen(dogId: dogId))
    }
    
    /// Un paseo visto por el refugio, con quién lo hizo.
    func openWalk(_ walk: ShelterWalk)
    {
        let store = ShelterManager.shared
        let detail = Walk(id: walk.id, startedAt: walk.startedAt, endedAt: walk.endedAt, distance: walk.distance, dog: store.dog(walk.dogId), shelter: store.shelter)
        push(WalkDetailScreen(walk: detail, walker: store.people[walk.userId], isOngoing: walk.isOngoing))
    }
    
    // MARK: - Messages
    func openMessages()
    {
        push(ConversationsScreen())
    }
    
    func openChat(_ account: Account)
    {
        push(ChatScreen(account: account))
    }
    
    // MARK: - Accounts
    func openFollows(_ userId: UUID, _ kind: FollowKind)
    {
        push(FollowListScreen(userId: userId, kind: kind))
    }
    
    /// Reportar o bloquear una cuenta. `onBlock` se llama cuando queda bloqueada.
    func showOptions(_ account: Account, onBlock: @escaping () -> Void = {})
    {
        let isBlocked = MessageManager.shared.blockedIds.contains(account.id)
        
        showAlert(AppAlert(title: .text(account.name), message: .accountOptionsInfo, image: .dogSit, actions: [
            AppAlert.Action(title: .report) { self.push(ReportScreen(account: account)) },
            AppAlert.Action(title: isBlocked ? .unblock : .block, style: .destructive) { isBlocked ? self.unblock(account) : self.confirmBlock(account, onBlock) },
            AppAlert.Action(title: .goBack, style: .cancel)
        ]))
    }
    
    func unblock(_ account: Account)
    {
        setBlock(false, account)
    }
    
    private func confirmBlock(_ account: Account, _ onBlock: @escaping () -> Void)
    {
        showAlert(.confirm(.blockQuestion(account.name), message: .blockInfo, accept: .block, isDestructive: true) { self.setBlock(true, account, onBlock) })
    }
    
    private func setBlock(_ isBlocked: Bool, _ account: Account, _ onDone: @escaping () -> Void = {})
    {
        Task
        {
            do
            {
                try await AccountRequest().setBlock(isBlocked, userId: account.id)
                await MessageManager.shared.loadBlocked()
                await MessageManager.shared.load()
                onDone()
            }
            catch
            {
                showError(error, title: .thatDidntWork)
            }
        }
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
