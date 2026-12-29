import Combine
import PhotosUI
import SwiftUI

class EditProfileViewModel: BaseViewModel
{
    @Published var state = EditProfileState()
    
    let request = ProfileRequest()
    private let onSave: () async -> Void
    
    
    // MARK: - Init
    init(profile: Profile, avatar: UIImage?, onSave: @escaping () async -> Void)
    {
        self.onSave = onSave
        super.init()
        
        state.profile = profile
        state.firstName = profile.firstName
        state.lastName = profile.lastName
        state.phone = profile.phone ?? ""
        state.city = profile.city ?? ""
        state.bio = profile.bio ?? ""
        state.avatar = avatar
    }
    
    
    // MARK: - Methods
    func loadPhoto() async
    {
        guard let pickerItem = state.pickerItem else { return }
        
        state.isLoadingPhoto = true
        defer { state.isLoadingPhoto = false }
        
        let data = try? await pickerItem.loadTransferable(type: Data.self)
        guard !Task.isCancelled else { return }
        
        guard let data, let jpeg = ImageResizer.jpeg(from: data) else
        {
            showAlert(title: .photoUnavailable, text: .photoNotOpened)
            return
        }
        
        state.avatar = UIImage(data: jpeg)
        state.change = .new(jpeg)
    }
    
    func save()
    {
        guard !state.firstName.trimmed.isEmpty, !state.lastName.trimmed.isEmpty else
        {
            showAlert(title: .missingInformation, text: .enterFullName)
            return
        }
        
        state.isSaving = true
        
        Task
        {
            defer { state.isSaving = false }
            
            do
            {
                let phone = state.phone.trimmed, city = String(state.city.trimmed.prefix(60)), bio = state.bio.trimmed
                
                try await request.updateMyProfile(
                    state.profile,
                    firstName: state.firstName.trimmed,
                    lastName: state.lastName.trimmed,
                    phone: phone.isEmpty ? nil : phone,
                    city: city.isEmpty ? nil : city,
                    bio: bio.isEmpty ? nil : bio,
                    avatar: state.change
                )
                
                await onSave()
                pop()
            }
            catch
            {
                showError(error, title: .errorTitle, text: .changesNotSaved)
            }
        }
    }
    
    func removePhoto()
    {
        state.pickerItem = nil
        state.avatar = nil
        state.change = state.profile.avatarPath == nil ? .none : .remove
    }
}
