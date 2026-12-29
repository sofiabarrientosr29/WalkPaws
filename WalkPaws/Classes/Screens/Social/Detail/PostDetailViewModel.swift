import Combine
import Foundation

class PostDetailViewModel: BaseViewModel
{
    @Published var state = PostDetailState()
    
    let request = PostRequest()
    /// La lista de la que viene, o una nueva si se abre desde otro sitio.
    let social: SocialViewModel
    
    
    // MARK: - Init
    init(post: Post, social: SocialViewModel? = nil, opensAuthor: Bool = true)
    {
        self.social = social ?? SocialViewModel()
        super.init()
        
        state.initial = post
        state.opensAuthor = opensAuthor
        if social == nil { Task { await self.social.prepare(post) } }
    }
    
    
    // MARK: - Methods
    func loadComments() async
    {
        do
        {
            state.comments = try await social.getComments(state.initial)
            state.hasCommentsError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasCommentsError = state.comments == nil
        }
    }
    
    func send()
    {
        let text = state.comment.trimmed
        state.isSending = true
        
        Task
        {
            defer { state.isSending = false }
            
            do
            {
                try await request.addComment(text, postId: state.initial.id)
                state.comment = ""
                await loadComments()
            }
            catch
            {
                showError(error, title: .couldntSend)
            }
        }
    }
    
    func confirmDelete(_ comment: PostComment)
    {
        showAlert(.confirm(.deleteCommentQuestion, message: .thisCantBeUndone, accept: .delete, isDestructive: true) { self.delete(comment) })
    }
    
    private func delete(_ comment: PostComment)
    {
        Task
        {
            do
            {
                try await request.deleteComment(comment.id)
                await loadComments()
            }
            catch
            {
                showError(error, title: .couldntDelete)
            }
        }
    }
    
    // MARK: - Delete
    private func delete()
    {
        state.isDeleting = true
        
        Task
        {
            defer { state.isDeleting = false }
            
            do
            {
                try await social.delete(state.initial)
                pop()
            }
            catch
            {
                showError(error, title: .couldntDelete)
            }
        }
    }
    
    func like()
    {
        let post = social.state.posts.first { $0.id == state.initial.id } ?? state.initial
        Task { await social.toggleLike(post) }
    }
    
    func confirmDeletePost()
    {
        showAlert(.deletePost(delete))
    }
}
