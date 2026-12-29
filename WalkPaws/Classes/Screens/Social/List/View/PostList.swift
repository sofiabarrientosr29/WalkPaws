import SwiftUI

/// Publicaciones y lo que se abre al tocarlas. La usan Social y los perfiles.
struct PostList: View
{
    let viewModel: SocialViewModel
    @ObservedObject var state: SocialState
    /// Dentro de un perfil no hace falta abrirlo otra vez.
    let opensAuthor: Bool
    
    
    // MARK: - Init
    init(viewModel: SocialViewModel, opensAuthor: Bool = true)
    {
        self.viewModel = viewModel
        self.opensAuthor = opensAuthor
        state = viewModel.state
    }
    
    
    // MARK: - Body
    var body: some View
    {
        LazyVStack(spacing: 18)
        {
            ForEach(state.posts)
            {
                post in
                let author = state.authors[post.userId]
                
                PostCard(
                    post: post,
                    author: author,
                    avatarURL: state.avatarURL(of: author),
                    photoURLs: state.photoURLs(of: post),
                    isMine: post.userId == state.currentUserId,
                    isLiked: state.likedIds.contains(post.id),
                    onOpen: { viewModel.open(post, opensAuthor: opensAuthor) },
                    onLike: { viewModel.like(post) },
                    onDelete: { viewModel.confirmDelete(post) },
                    onAuthor: opensAuthor ? { if let author { viewModel.openAuthor(author) } } : nil,
                    onDog: viewModel.openDog,
                    onShelter: viewModel.openShelter
                )
                .task { if post.id == state.posts.last?.id { await viewModel.loadMore() } }
            }
        }
    }
}
