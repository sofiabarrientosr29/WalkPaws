import Combine
import Foundation

class EditShelterState: ObservableObject
{
    @Published var shelter = Shelter()
    @Published var description = ""
    @Published var phone = ""
    @Published var photo: Data?
    @Published var cover: Data?
    @Published var isSaving = false
}
