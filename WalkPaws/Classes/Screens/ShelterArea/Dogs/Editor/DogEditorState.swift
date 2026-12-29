import Combine
import PhotosUI
import SwiftUI

@MainActor
class DogEditorState: ObservableObject
{
    /// Sin perro, es uno nuevo.
    @Published var dog: Dog?
    @Published var draft = DogDraft(nil)
    @Published var pickerItems: [PhotosPickerItem] = []
    @Published var isLoadingPhotos = false
    @Published var hasChanges = false
    @Published var isSaving = false
    
    let store = ShelterManager.shared
    
    
    // MARK: - Others
    /// Con donaciones o con la factura sin entregar, Supabase no deja cambiar la operación.
    var isOperationLocked: Bool
    {
        guard let dog, dog.operationCost != nil else { return false }
        if dog.operationCollectedAt != nil { return store.pendingInvoices.contains { $0.dogId == dog.id } }
        return dog.operationRaised > 0
    }
    
    /// La anterior está cobrada y justificada: se puede empezar otra.
    var isOperationClosed: Bool { dog?.operationCollectedAt != nil && !isOperationLocked }
}
