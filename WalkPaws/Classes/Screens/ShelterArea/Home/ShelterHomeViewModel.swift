import Combine
import Foundation

class ShelterHomeViewModel: ShelterSectionViewModel
{
    // MARK: - Methods
    func addDog()
    {
        push(DogEditorScreen(dog: nil))
    }
    
    func createPost()
    {
        push(CreatePostScreen())
    }
}
