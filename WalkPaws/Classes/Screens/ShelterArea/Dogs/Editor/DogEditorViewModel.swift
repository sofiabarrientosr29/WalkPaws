import Combine
import PhotosUI
import SwiftUI

class DogEditorViewModel: BaseViewModel
{
    @Published var state = DogEditorState()
    
    let request = ShelterAccountRequest()
    
    
    // MARK: - Init
    init(dog: Dog?)
    {
        super.init()
        
        state.dog = dog
        state.draft = DogDraft(dog)
    }
    
    
    // MARK: - Methods
    func close()
    {
        guard !state.isSaving else { return }
        
        if state.hasChanges
        {
            showAlert(.confirm(.leaveWithoutSaving, message: .youllLoseYourChanges, accept: .leave, cancel: .keepEditing, isDestructive: true, action: pop))
        }
        else { pop() }
    }
    
    func loadPhotos() async
    {
        guard !state.pickerItems.isEmpty else { return }
        
        state.isLoadingPhotos = true
        defer { state.isLoadingPhotos = false }
        
        var hasFailed = false
        
        for item in state.pickerItems
        {
            let data = try? await item.loadTransferable(type: Data.self)
            guard !Task.isCancelled else { return }
            
            if let data, let jpeg = ImageResizer.jpeg(from: data, maxSize: 1400)
            {
                if state.draft.photos.count < Constants.maxDogPhotos { state.draft.photos.append(DogDraft.Photo(source: .new(jpeg))) }
            }
            else { hasFailed = true }
        }
        
        state.pickerItems = []
        if hasFailed { showAlert(title: .photoUnavailable, text: .photoNotOpened) }
    }
    
    func save()
    {
        guard let shelter = ShelterManager.shared.shelter else { return }
        
        guard !state.draft.name.trimmed.isEmpty, !state.draft.breed.trimmed.isEmpty else
        {
            showAlert(title: .missingInformation, text: .enterNameAndBreed)
            return
        }
        
        guard !state.draft.photos.isEmpty else
        {
            showAlert(title: .photoMissing, text: .addOnePhoto)
            return
        }
        
        if state.draft.hasOperation, state.draft.operationTitle.trimmed.isEmpty || !(1...50_000).contains(state.draft.cost ?? 0)
        {
            showAlert(title: .checkTheOperation, text: .enterOperationAndCost)
            return
        }
        
        state.isSaving = true
        
        Task
        {
            defer { state.isSaving = false }
            
            do
            {
                try await request.saveDog(state.draft, dog: state.dog, shelterId: shelter.id)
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
