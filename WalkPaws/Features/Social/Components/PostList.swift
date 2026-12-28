import SwiftUI

/// Publicaciones y lo que se abre al tocarlas. La usan Social y los perfiles.
struct PostList: View
{
    let viewModel: SocialViewModel
    /// Dentro de un perfil no hace falta abrirlo otra vez.
    var opensAuthor = true
    
    @State private var alert: AppAlert?
    
    @Environment(Router.self) private var router
    
    var body: some View
    {
        LazyVStack(spacing: 18)
        {
            ForEach(viewModel.posts)
            {
                post in
                let author = viewModel.authors[post.user_id]
                
                PostCard(
                    post: post,
                    author: author,
                    avatarURL: viewModel.avatarURL(of: author),
                    photoURLs: viewModel.photoURLs(of: post),
                    isMine: post.user_id == viewModel.currentUserId,
                    isLiked: viewModel.likedIds.contains(post.id),
                    onOpen: { router.open { PostDetailView(post: post, viewModel: viewModel, opensAuthor: opensAuthor) } },
                    onLike: { Task { await viewModel.toggleLike(post) } },
                    onDelete: { confirmDelete(post) },
                    onAuthor: opensAuthor ? { if let author { router.open(author) } } : nil,
                    onDog: { router.open($0, $1) },
                    onShelter: { router.open($0) }
                )
                .task { if post.id == viewModel.posts.last?.id { await viewModel.loadMore() } }
            }
        }
        .appAlert($alert)
    }
    
    private func confirmDelete(_ post: Post)
    {
        alert = .deletePost
        {
            Task
            {
                do { try await viewModel.delete(post) }
                catch
                {
                    print("ERROR DELETE POST:", error)
                    alert = .deletePostFailed
                }
            }
        }
    }
}

extension AppAlert
{
    static func deletePost(_ action: @escaping () -> Void) -> AppAlert
    {
        .confirm(tr("¿Eliminar publicación?"), message: tr("Se borrarán también sus fotos y vídeos. No se puede deshacer."), accept: tr("Eliminar"), isDestructive: true, action: action)
    }
    
    static var deletePostFailed: AppAlert
    {
        AppAlert(title: tr("No se pudo eliminar"), message: tr("Revisa tu conexión e inténtalo de nuevo."))
    }
}
