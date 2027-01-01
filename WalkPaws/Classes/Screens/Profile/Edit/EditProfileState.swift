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
  @Published var change = ProfileRequest.PhotoChange.none
  @Published var coverURL: URL?
  /// Portada nueva, si se ha elegido.
  @Published var cover: Data?
  @Published var removesCover = false
  @Published var pickerItem: PhotosPickerItem?
  @Published var isLoadingPhoto = false
  @Published var isSaving = false
  
  
  // MARK: - Others
  var hasCover: Bool { cover != nil || (profile.coverPath != nil && !removesCover) }
  
  var coverChange: ProfileRequest.PhotoChange
  {
    if let cover { return .new(cover) }
    return removesCover ? .remove : .none
  }
  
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
