import SwiftUI

/// Publicación completa: las fotos en grande, el texto entero y el paseo.
struct PostDetailView: View
{
    private let initial: Post
    let viewModel: SocialViewModel
    let opensAuthor: Bool
    
    @State private var comments: [PostComment]?
    @State private var hasCommentsError = false
    @State private var comment = ""
    @State private var isSending = false
    @State private var isDeleting = false
    @State private var alert: AppAlert?
    
    @Environment(\.dismiss) private var dismiss
    @Environment(Router.self) private var router
    
    init(post: Post, viewModel: SocialViewModel, opensAuthor: Bool = true)
    {
        initial = post
        self.viewModel = viewModel
        self.opensAuthor = opensAuthor
    }
    
    /// La de la lista tiene los me gusta y comentarios al día.
    private var post: Post { viewModel.posts.first { $0.id == initial.id } ?? initial }
    
    private var author: Author? { viewModel.authors[post.user_id] }
    
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                PostAuthor(
                    author: author,
                    avatarURL: viewModel.avatarURL(of: author),
                    date: post.created_at,
                    action: opensAuthor ? { if let author { router.open(author) } } : nil
                )
                
                VStack(alignment: .leading, spacing: 8)
                {
                    Text(post.title)
                        .font(Fonts.hand(28))
                        .foregroundStyle(Colors.darkGreen)
                        .accessibilityAddTraits(.isHeader)
                    
                    if let description = post.description, !description.isEmpty
                    {
                        Text(description).font(Fonts.Manrope.medium(16)).foregroundStyle(Colors.green).textSelection(.enabled)
                    }
                }
                
                let photos = viewModel.photoURLs(of: post)
                if !photos.isEmpty { PhotoCarousel(urls: photos, height: 360) }
                
                if let meters = post.distance_m
                {
                    DetailSection(title: tr("El paseo"))
                    {
                        WalkHighlight(
                            dog: post.dog,
                            shelter: post.shelter,
                            meters: meters,
                            duration: TimeInterval(post.duration_s ?? 0),
                            route: post.route ?? [],
                            onDog: { if let dog = post.dog, let shelter = post.shelter { router.open(dog, shelter) } },
                            onShelter: { if let shelter = post.shelter { router.open(shelter) } }
                        )
                    }
                }
                
                PostActions(likes: post.likesCount, comments: post.commentsCount, isLiked: viewModel.likedIds.contains(post.id), onLike: { Task { await viewModel.toggleLike(post) } }, onComment: {})
                
                PostComments(post: post, viewModel: viewModel, comments: comments, hasError: hasCommentsError, onDelete: confirmDelete)
                
                if post.user_id == viewModel.currentUserId
                {
                    Button("Eliminar publicación") { alert = .deletePost(delete) }
                        .font(Fonts.Manrope.bold(15))
                        .foregroundStyle(Colors.gray)
                        .underline()
                        .disabled(isDeleting)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { CommentBar(isSending: isSending, text: $comment, onSend: send) }
        .detailScreen()
        .appAlert($alert)
        .task { await loadComments() }
    }
    
    // MARK: - Comments
    private func loadComments() async
    {
        do
        {
            comments = try await viewModel.getComments(initial)
            hasCommentsError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD COMMENTS:", error)
            hasCommentsError = comments == nil
        }
    }
    
    private func send()
    {
        let text = comment.trimmed
        isSending = true
        
        Task
        {
            defer { isSending = false }
            
            do
            {
                try await PostRequest.shared.addComment(text, postId: initial.id)
                comment = ""
                await loadComments()
            }
            catch
            {
                print("ERROR COMMENT:", error)
                alert = AppAlert(title: tr("No se pudo enviar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
            }
        }
    }
    
    private func confirmDelete(_ comment: PostComment)
    {
        alert = .confirm(tr("¿Eliminar comentario?"), message: tr("No se puede deshacer."), accept: tr("Eliminar"), isDestructive: true)
        {
            Task
            {
                do
                {
                    try await PostRequest.shared.deleteComment(comment.id)
                    await loadComments()
                }
                catch
                {
                    print("ERROR DELETE COMMENT:", error)
                    alert = .deletePostFailed
                }
            }
        }
    }
    
    // MARK: - Delete
    private func delete()
    {
        isDeleting = true
        
        Task
        {
            defer { isDeleting = false }
            
            do
            {
                try await viewModel.delete(post)
                dismiss()
            }
            catch
            {
                print("ERROR DELETE POST:", error)
                alert = .deletePostFailed
            }
        }
    }
}
