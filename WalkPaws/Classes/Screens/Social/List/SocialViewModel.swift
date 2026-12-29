import Combine
import Foundation

class SocialViewModel: BaseViewModel
{
    @Published var state = SocialState()
    
    /// En un perfil solo salen las publicaciones de esa persona.
    private let userId: UUID?
    private var isLoadingMore = false
    private var savingLikes: Set<UUID> = []
    private var loadedFilter: PostFilter?
    private let pageSize = 15
    
    
    // MARK: - Init
    /// En un perfil comparte las alertas de su pantalla.
    init(userId: UUID? = nil, uiState: UIState? = nil)
    {
        self.userId = userId
        super.init(uiState)
    }
    
    
    // MARK: - Methods
    func load() async
    {
        let filter = state.filter
        
        // Al cambiar de filtro no se dejan a la vista las publicaciones del anterior.
        if loadedFilter != filter { state.posts = [] }
        state.isLoading = state.posts.isEmpty
        
        // Al volver de una ficha se recargan todas las que ya se veían, para no perder el sitio.
        let count = max(pageSize, state.posts.count)
        
        do
        {
            state.currentUserId = try await AuthRequest().getUserId()
            let page = try await PostRequest().getPosts(userIds: userIds(filter), from: 0, count: count)
            await loadExtras(page)
            guard !Task.isCancelled, filter == state.filter else { return }
            
            state.posts = page
            state.hasMore = page.count == count
            state.hasError = false
            loadedFilter = filter
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = true
        }
        
        state.isLoading = false
    }
    
    /// Para abrir una publicación sin pasar por la lista.
    func prepare(_ post: Post) async
    {
        guard !state.posts.contains(where: { $0.id == post.id }) else { return }
        state.currentUserId = try? await AuthRequest().getUserId()
        await loadExtras([post])
        state.posts.append(post)
    }
    
    func loadMore() async
    {
        guard state.hasMore, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        
        let filter = state.filter
        
        do
        {
            let page = try await PostRequest().getPosts(userIds: userIds(filter), from: state.posts.count, count: pageSize)
            await loadExtras(page)
            guard filter == state.filter else { return }
            
            // Si alguien publica mientras tanto, la página se desplaza y repite alguna.
            let known = Set(state.posts.map(\.id))
            state.posts += page.filter { !known.contains($0.id) }
            state.hasMore = page.count == pageSize
        }
        catch { }
    }
    
    func delete(_ post: Post) async throws
    {
        try await PostRequest().delete(post)
        state.posts.removeAll { $0.id == post.id }
    }
    
    // MARK: - Likes and comments
    /// El corazón cambia al momento y vuelve atrás si no se pudo guardar.
    func toggleLike(_ post: Post) async
    {
        guard !savingLikes.contains(post.id) else { return }
        savingLikes.insert(post.id)
        defer { savingLikes.remove(post.id) }
        
        let isLiked = !state.likedIds.contains(post.id)
        setLike(isLiked, post.id)
        
        do { try await PostRequest().setLike(isLiked, postId: post.id) }
        catch
        {
            setLike(!isLiked, post.id)
        }
    }
    
    private func setLike(_ isLiked: Bool, _ id: UUID)
    {
        if isLiked { state.likedIds.insert(id) } else { state.likedIds.remove(id) }
        if let index = state.posts.firstIndex(where: { $0.id == id }) { state.posts[index].likesCount += isLiked ? 1 : -1 }
    }
    
    func getComments(_ post: Post) async throws -> [PostComment]
    {
        let comments = try await PostRequest().getComments(post.id)
        await loadAuthors(comments.map(\.userId))
        if let index = state.posts.firstIndex(where: { $0.id == post.id }) { state.posts[index].commentsCount = comments.count }
        return comments
    }
    
    private func userIds(_ filter: PostFilter) async throws -> [UUID]?
    {
        if let userId { return [userId] }
        
        return switch filter
        {
        case .all: nil
        case .following: Array(try await ProfileRequest().getFollowingIds())
        case .mine: [try await AuthRequest().getUserId()]
        }
    }
    
    /// Nombres y fotos. Si algo falla, la publicación se lee igual.
    private func loadExtras(_ page: [Post]) async
    {
        async let photos = try? PostRequest().getPhotoURLs(page.flatMap(\.photoPaths))
        async let liked = try? PostRequest().getLikedIds(page.map(\.id))
        await loadAuthors(page.map(\.userId))
        
        state.photoURLs.merge(await photos ?? [:]) { $1 }
        if let liked = await liked { state.likedIds = state.likedIds.subtracting(page.map(\.id)).union(liked) }
    }
    
    /// Quien no está entre los usuarios es un refugio.
    private func loadAuthors(_ userIds: [UUID]) async
    {
        let ids = Array(Set(userIds))
        guard let profiles = try? await ProfileRequest().getProfiles(ids) else { return }
        
        let others = Set(ids).subtracting(profiles.map(\.id))
        async let avatars = try? PostRequest().getAvatarURLs(profiles.compactMap(\.avatarPath))
        async let shelters = try? ShelterRequest().getShelters(profileIds: Array(others))
        
        state.avatarURLs.merge(await avatars ?? [:]) { $1 }
        for profile in profiles { state.authors[profile.id] = .user(profile) }
        for shelter in await shelters ?? [] { state.authors[shelter.profileId] = .shelter(shelter) }
    }
    
    // MARK: - Actions
    func create()
    {
        push(CreatePostScreen())
    }
    
    func open(_ post: Post, opensAuthor: Bool)
    {
        push(PostDetailScreen(post: post, social: self, opensAuthor: opensAuthor))
    }
    
    func like(_ post: Post)
    {
        Task { await toggleLike(post) }
    }
    
    func confirmDelete(_ post: Post)
    {
        showAlert(.deletePost
        {
            Task
            {
                do { try await self.delete(post) }
                catch
                {
                    self.showError(error, title: .couldntDelete)
                }
            }
        })
    }
}
