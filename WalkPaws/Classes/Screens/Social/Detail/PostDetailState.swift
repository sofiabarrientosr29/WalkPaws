import Combine
import Foundation

class PostDetailState: ObservableObject
{
    /// La que se abrió. En `social` está la que tiene los me gusta y comentarios al día.
    @Published var initial = Post()
    @Published var opensAuthor = true
    @Published var comments: [PostComment]?
    @Published var hasCommentsError = false
    @Published var comment = ""
    @Published var isSending = false
    @Published var isDeleting = false
}
