import Combine
import Foundation

class ApplicationViewModel: BaseViewModel
{
    @Published var state = ApplicationState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            state.application = try await request.getApplication()
            state.hasLoaded = true
            state.hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = !state.hasLoaded
        }
    }
    
    /// Si ya está aprobada, la sesión pasa sola a la zona del refugio.
    func check() async
    {
        state.isWorking = true
        defer { state.isWorking = false }
        
        await AppSingleton.shared.refresh()
        await load()
    }
    
    func confirmUser()
    {
        showAlert(.confirm(.switchToUserQuestion, message: .switchToUserInfo, accept: .wantToWalkDogs, action: becomeUser))
    }
    
    private func becomeUser()
    {
        state.isWorking = true
        
        Task
        {
            defer { state.isWorking = false }
            
            do
            {
                try await request.cancelApplication()
                try await AuthRequest().becomeUser()
                await AppSingleton.shared.refresh()
            }
            catch
            {
                showError(error, title: .errorTitle)
            }
        }
    }
}
