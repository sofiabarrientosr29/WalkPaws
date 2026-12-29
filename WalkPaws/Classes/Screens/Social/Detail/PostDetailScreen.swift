import SwiftUI

/// Publicación completa: las fotos en grande, el texto entero y el paseo.
struct PostDetailScreen: View
{
    @StateObject var viewModel: PostDetailViewModel
    
    
    // MARK: - Init
    init(post: Post, social: SocialViewModel? = nil, opensAuthor: Bool = true)
    {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post, social: social, opensAuthor: opensAuthor))
    }
    
    
    // MARK: - Body
    var body: some View
    {
        BaseScreen(viewModel.uiState)
        {
            PostDetailView(
                state: viewModel.state,
                social: viewModel.social.state,
                onAuthor: viewModel.openAuthor,
                onDog: viewModel.openDog,
                onShelter: viewModel.openShelter,
                onLike: viewModel.like,
                onSend: viewModel.send,
                onDeleteComment: viewModel.confirmDelete,
                onDelete: viewModel.confirmDeletePost
            )
        }
        .task { await viewModel.loadComments() }
    }
}


struct PostDetailView: View
{
    @ObservedObject var state: PostDetailState
    @ObservedObject var social: SocialState
    var onAuthor: (Author) -> Void = { _ in }
    var onDog: (Dog?, Shelter?) -> Void = { _, _ in }
    var onShelter: (Shelter) -> Void = { _ in }
    var onLike: () -> Void = {}
    var onSend: () -> Void = {}
    var onDeleteComment: (PostComment) -> Void = { _ in }
    var onDelete: () -> Void = {}
    
    
    // MARK: - Body
    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                PostAuthor(
                    author: author,
                    avatarURL: social.avatarURL(of: author),
                    date: post.createdAt,
                    action: state.opensAuthor ? { if let author { onAuthor(author) } } : nil
                )
                
                VStack(alignment: .leading, spacing: 8)
                {
                    Text(post.title)
                        .style(Styles.title3)
                        .accessibilityAddTraits(.isHeader)
                    
                    if let description = post.description, !description.isEmpty
                    {
                        Text(description).style(Styles.text1).textSelection(.enabled)
                    }
                }
                
                let photos = social.photoURLs(of: post)
                if !photos.isEmpty { PhotoCarousel(urls: photos, height: 360) }
                
                if let meters = post.distance
                {
                    DetailSection(title: .theWalk)
                    {
                        WalkHighlight(
                            dog: post.dog,
                            shelter: post.shelter,
                            meters: meters,
                            duration: TimeInterval(post.duration ?? 0),
                            route: post.route ?? [],
                            onDog: { onDog(post.dog, post.shelter) },
                            onShelter: { if let shelter = post.shelter { onShelter(shelter) } }
                        )
                    }
                }
                
                PostActions(likes: post.likesCount, comments: post.commentsCount, isLiked: social.likedIds.contains(post.id), onLike: onLike, onComment: {})
                
                PostComments(post: post, social: social, comments: state.comments, hasError: state.hasCommentsError, onDelete: onDeleteComment, onAuthor: onAuthor)
                
                if post.userId == social.currentUserId
                {
                    Button(.deletePost, action: onDelete)
                        .style(Styles.link)
                        .underline()
                        .disabled(state.isDeleting)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { CommentBar(isSending: state.isSending, text: $state.comment, onSend: onSend) }
        .detailScreen()
    }
    
    private var post: Post { social.posts.first { $0.id == state.initial.id } ?? state.initial }
    private var author: Author? { social.authors[post.userId] }
}


// MARK: - Preview
#Preview { PostDetailView(state: PostDetailState(), social: SocialState()) }
