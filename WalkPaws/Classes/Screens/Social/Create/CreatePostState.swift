import Combine
import PhotosUI
import SwiftUI

@MainActor
class CreatePostState: ObservableObject
{
    @Published var walk: Walk?
    @Published var route: [[Double]] = []
    @Published var title = ""
    @Published var description = ""
    @Published var media: [PostMedia] = []
    @Published var pickerItems: [PhotosPickerItem] = []
    @Published var isLoadingMedia = false
    @Published var isPublishing = false
    
    let session = AppSingleton.shared
    
    
    // MARK: - Others
    var hasDraft: Bool
    {
        !title.trimmed.isEmpty || !description.trimmed.isEmpty || !media.isEmpty
    }
}
