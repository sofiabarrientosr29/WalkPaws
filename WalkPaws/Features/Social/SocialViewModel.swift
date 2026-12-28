import Foundation
import Observation

enum PostFilter: CaseIterable
{
    case all
    case following
    case mine
    
    var title: String
    {
        switch self
        {
        case .all: tr("Todas")
        case .following: tr("Siguiendo")
        case .mine: tr("Mis publicaciones")
        }
    }
}

@Observable
final class SocialViewModel
{
    var filter: PostFilter = .all
    
    /// En un perfil solo salen las publicaciones de esa persona.
    private let userId: UUID?
    
    private(set) var posts: [Post] = []
    private(set) var authors: [UUID: Author] = [:]
    private(set) var likedIds: Set<UUID> = []
    private(set) var photoURLs: [String: URL] = [:]
    private(set) var avatarURLs: [String: URL] = [:]
    private(set) var currentUserId: UUID?
    private(set) var isLoading = true
    private(set) var hasError = false
    private(set) var hasMore = false
    
    private var isLoadingMore = false
    private var savingLikes: Set<UUID> = []
    private var loadedFilter: PostFilter?
    private let pageSize = 15
    
    init(userId: UUID? = nil)
    {
        self.userId = userId
    }
    
    func avatarURL(of author: Author?) -> URL?
    {
        switch author
        {
        case .user(let profile): profile.avatar_path.flatMap { avatarURLs[$0] }
        case .shelter(let shelter): shelter.profile_image_url.flatMap(URL.init(string:))
        case nil: nil
        }
    }
    
    func photoURLs(of post: Post) -> [URL]
    {
        post.photo_paths.compactMap { photoURLs[$0] }
    }
    
    func load() async
    {
        let filter = filter
        
        // Al cambiar de filtro no se dejan a la vista las publicaciones del anterior.
        if loadedFilter != filter { posts = [] }
        isLoading = posts.isEmpty
        
        // Al volver de una ficha se recargan todas las que ya se veían, para no perder el sitio.
        let count = max(pageSize, posts.count)
        
        do
        {
            currentUserId = try await AuthRequest.shared.currentUserId()
            let page = try await PostRequest.shared.getPosts(userIds: userIds(filter), from: 0, count: count)
            await loadExtras(page)
            guard !Task.isCancelled, filter == self.filter else { return }
            
            posts = page
            hasMore = page.count == count
            hasError = false
            loadedFilter = filter
        }
        catch
        {
            guard !Task.isCancelled else { return }
            print("ERROR LOAD POSTS:", error)
            hasError = true
        }
        
        isLoading = false
    }
    
    /// Para abrir una publicación sin pasar por la lista.
    func prepare(_ post: Post) async
    {
        guard !posts.contains(where: { $0.id == post.id }) else { return }
        currentUserId = try? await AuthRequest.shared.currentUserId()
        await loadExtras([post])
        posts.append(post)
    }
    
    func loadMore() async
    {
        guard hasMore, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        
        let filter = filter
        
        do
        {
            let page = try await PostRequest.shared.getPosts(userIds: userIds(filter), from: posts.count, count: pageSize)
            await loadExtras(page)
            guard filter == self.filter else { return }
            
            // Si alguien publica mientras tanto, la página se desplaza y repite alguna.
            let known = Set(posts.map(\.id))
            posts += page.filter { !known.contains($0.id) }
            hasMore = page.count == pageSize
        }
        catch { print("ERROR LOAD MORE POSTS:", error) }
    }
    
    func delete(_ post: Post) async throws
    {
        try await PostRequest.shared.delete(post)
        posts.removeAll { $0.id == post.id }
    }
    
    // MARK: - Likes and comments
    /// El corazón cambia al momento y vuelve atrás si no se pudo guardar.
    func toggleLike(_ post: Post) async
    {
        guard !savingLikes.contains(post.id) else { return }
        savingLikes.insert(post.id)
        defer { savingLikes.remove(post.id) }
        
        let isLiked = !likedIds.contains(post.id)
        setLike(isLiked, post.id)
        
        do { try await PostRequest.shared.setLike(isLiked, postId: post.id) }
        catch
        {
            print("ERROR LIKE:", error)
            setLike(!isLiked, post.id)
        }
    }
    
    private func setLike(_ isLiked: Bool, _ id: UUID)
    {
        if isLiked { likedIds.insert(id) } else { likedIds.remove(id) }
        if let index = posts.firstIndex(where: { $0.id == id }) { posts[index].likesCount += isLiked ? 1 : -1 }
    }
    
    func getComments(_ post: Post) async throws -> [PostComment]
    {
        let comments = try await PostRequest.shared.getComments(post.id)
        await loadAuthors(comments.map(\.user_id))
        if let index = posts.firstIndex(where: { $0.id == post.id }) { posts[index].commentsCount = comments.count }
        return comments
    }
    
    private func userIds(_ filter: PostFilter) async throws -> [UUID]?
    {
        if let userId { return [userId] }
        
        return switch filter
        {
        case .all: nil
        case .following: Array(try await ProfileRequest.shared.getFollowingIds())
        case .mine: [try await AuthRequest.shared.currentUserId()]
        }
    }
    
    /// Nombres y fotos. Si algo falla, la publicación se lee igual.
    private func loadExtras(_ page: [Post]) async
    {
        async let photos = try? PostRequest.shared.getPhotoURLs(page.flatMap(\.photo_paths))
        async let liked = try? PostRequest.shared.getLikedIds(page.map(\.id))
        await loadAuthors(page.map(\.user_id))
        
        photoURLs.merge(await photos ?? [:]) { $1 }
        if let liked = await liked { likedIds = likedIds.subtracting(page.map(\.id)).union(liked) }
    }
    
    /// Quien no está entre los usuarios es un refugio.
    private func loadAuthors(_ userIds: [UUID]) async
    {
        let ids = Array(Set(userIds))
        guard let profiles = try? await ProfileRequest.shared.getProfiles(ids) else { return }
        
        let others = Set(ids).subtracting(profiles.map(\.id))
        async let avatars = try? PostRequest.shared.getAvatarURLs(profiles.compactMap(\.avatar_path))
        async let shelters = try? ShelterRequest.shared.getShelters(profileIds: Array(others))
        
        avatarURLs.merge(await avatars ?? [:]) { $1 }
        for profile in profiles { authors[profile.id] = .user(profile) }
        for shelter in await shelters ?? [] { authors[shelter.profile_id] = .shelter(shelter) }
    }
}
