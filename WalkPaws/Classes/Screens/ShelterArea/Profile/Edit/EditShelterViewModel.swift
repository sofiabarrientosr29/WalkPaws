import Combine
import Foundation

class EditShelterViewModel: BaseViewModel
{
    @Published var state = EditShelterState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Init
    init(shelter: Shelter)
    {
        super.init()
        
        state.shelter = shelter
        state.description = shelter.description ?? ""
        state.phone = shelter.phone ?? ""
    }
    
    
    // MARK: - Methods
    func showPhotoError()
    {
        showAlert(title: .photoUnavailable, text: .photoNotOpened)
    }
    
    func save()
    {
        state.isSaving = true
        
        Task
        {
            defer { state.isSaving = false }
            
            do
            {
                try await request.updateShelter(state.shelter, description: state.description.trimmed, phone: state.phone.trimmed, photo: state.photo, cover: state.cover)
                await ShelterManager.shared.load()
                pop()
            }
            catch
            {
                showError(error, title: .couldntSave)
            }
        }
    }
}
