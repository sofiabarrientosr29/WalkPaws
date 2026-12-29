import Combine
import Foundation

class ReviewEditorState: ObservableObject
{
    @Published var name = ""
    @Published var review: Review?
    @Published var rating = 0
    @Published var comment = ""
    @Published var isSaving = false
    
    let maxLength = 500
}
