import Combine
import PhotosUI
import SwiftUI

class EditProfileState: ObservableObject
{
    @Published var profile = Profile()
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var phone = ""
    @Published var city = ""
    @Published var bio = ""
    @Published var avatar: UIImage?
    @Published var change = ProfileRequest.AvatarChange.none
    @Published var pickerItem: PhotosPickerItem?
    @Published var isLoadingPhoto = false
    @Published var isSaving = false
    
    
    // MARK: - Others
    var hasPhoto: Bool
    {
        switch change
        {
        case .none: profile.avatarPath != nil
        case .new: true
        case .remove: false
        }
    }
}
