import Combine
import Foundation

class ManagedDogViewModel: BaseViewModel
{
    @Published var state = ManagedDogState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Init
    init(dogId: UUID)
    {
        super.init()
        state.dogId = dogId
    }
    
    
    // MARK: - Methods
    func confirmArchive(_ dog: Dog)
    {
        showAlert(.confirm(.removeDogQuestion(dog.name), message: .archiveDogInfo, accept: .remove, isDestructive: true)
        {
            self.run
            {
                try await self.request.archiveDog(dog.id)
                self.pop()
            }
        })
    }
    
    private func run(_ action: @escaping () async throws -> Void)
    {
        state.isWorking = true
        
        Task
        {
            defer { state.isWorking = false }
            
            do
            {
                try await action()
                await ShelterManager.shared.load()
            }
            catch
            {
                showError(error, title: .couldntSave)
            }
        }
    }
    
    func markWalked(_ dog: Dog)
    {
        run { try await self.request.markWalked(dog.id) }
    }
    
    func edit(_ dog: Dog)
    {
        push(DogEditorScreen(dog: dog))
    }
    
    /// La ficha, como la ven los demás.
    func preview(_ dog: Dog)
    {
        openDog(dog, ShelterManager.shared.shelter)
    }
}
