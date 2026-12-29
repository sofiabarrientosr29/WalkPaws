import Foundation
import Supabase

class PostRequest: Request
{
    static let path = "posts"
    
    
    // MARK: - Methods
    /// Con `userIds` solo devuelve las publicaciones de esas personas.
    func getPosts(userIds: [UUID]? = nil, from start: Int, count: Int) async throws -> [Post]
    {
        if let userIds, userIds.isEmpty { return [] }
        
        var query = client
            .from(Self.path)
            .select("id, user_id, title, description, photo_paths, distance_m, duration_s, route, created_at, dog:dogs(*), shelter:shelters(*), likes:post_likes(count), comments:post_comments(count)")
        
        if let userIds { query = query.in("user_id", values: userIds.map(\.uuidString)) }
        
        let params = try await getArray(query
            .order("created_at", ascending: false)
            .range(from: start, to: start + count - 1))
        
        return Post.mappingArray(params)
    }
    
    func publish(title: String, description: String?, media: [PostMedia], walkId: UUID?) async throws
    {
        let userId = try await getUserId()
        var paths: [String] = []
        
        do
        {
            for item in media
            {
                let path = "\(userId.uuidString)/\(UUID().uuidString).\(item.fileExtension)".lowercased()
                try await upload(item.data, to: path, bucket: Self.path, contentType: item.contentType)
                paths.append(path)
            }
            
            try await makeRequest(client
                .from(Self.path)
                .insert([
                    "title": AnyJSON.string(title),
                    "description": description.map(AnyJSON.string) ?? .null,
                    "photo_paths": .array(paths.map(AnyJSON.string)),
                    "walk_id": walkId.map { .string($0.uuidString) } ?? .null
                ]))
        }
        catch
        {
            await removeFiles(paths, bucket: Self.path)
            throw error
        }
    }
    
    func delete(_ post: Post) async throws
    {
        try await makeRequest(client.from(Self.path).delete().eq("id", value: post.id.uuidString))
        await removeFiles(post.photoPaths, bucket: Self.path)
    }
    
    // MARK: - Likes
    /// De estas publicaciones, las que me gustan.
    func getLikedIds(_ postIds: [UUID]) async throws -> Set<UUID>
    {
        guard !postIds.isEmpty else { return [] }
        
        let userId = try await getUserId()
        
        let params = try await getArray(client
            .from("post_likes")
            .select("post_id")
            .eq("user_id", value: userId.uuidString)
            .in("post_id", values: postIds.map(\.uuidString)))
        
        return Set(params.compactMap { UUID($0["post_id"] as? String) })
    }
    
    func setLike(_ isLiked: Bool, postId: UUID) async throws
    {
        if isLiked { try await makeRequest(client.from("post_likes").insert(["post_id": postId.uuidString], returning: .minimal)) }
        else
        {
            let userId = try await getUserId()
            try await makeRequest(client.from("post_likes").delete().eq("post_id", value: postId.uuidString).eq("user_id", value: userId.uuidString))
        }
    }
    
    /// Me gusta o comentarios de otras personas en estas publicaciones, para los avisos.
    func getActivity(_ table: String, postIds: [UUID], except userId: UUID) async throws -> [PostActivity]
    {
        guard !postIds.isEmpty else { return [] }
        
        let params = try await getArray(client
            .from(table)
            .select(table == "post_comments" ? "post_id, user_id, created_at, body" : "post_id, user_id, created_at")
            .in("post_id", values: postIds.map(\.uuidString))
            .neq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .limit(200))
        
        return PostActivity.mappingArray(params)
    }
    
    // MARK: - Comments
    func getComments(_ postId: UUID) async throws -> [PostComment]
    {
        let params = try await getArray(client
            .from("post_comments")
            .select("id, user_id, body, created_at")
            .eq("post_id", value: postId.uuidString)
            .order("created_at"))
        
        return PostComment.mappingArray(params)
    }
    
    func addComment(_ body: String, postId: UUID) async throws
    {
        try await makeRequest(client.from("post_comments").insert(["post_id": postId.uuidString, "body": body], returning: .minimal))
    }
    
    func deleteComment(_ id: UUID) async throws
    {
        try await makeRequest(client.from("post_comments").delete().eq("id", value: id.uuidString))
    }
    
    // MARK: - Photos and videos
    // Las fotos y los vídeos son privados: cada uno se ve con un enlace que caduca en una hora.
    func getPhotoURLs(_ paths: [String]) async throws -> [String: URL] { try await signedURLs(paths, bucket: Self.path) }
    func getAvatarURLs(_ paths: [String]) async throws -> [String: URL] { try await signedURLs(paths, bucket: ProfileRequest.avatars) }
    
    private func signedURLs(_ paths: [String], bucket: String) async throws -> [String: URL]
    {
        // Los datos de ejemplo usan fotos de Unsplash, que ya son un enlace.
        let samples = paths.filter { $0.hasPrefix(Urls.samplePhotos) }
        var urls = Dictionary(samples.compactMap { path in URL(string: path).map { (path, $0) } }) { $1 }
        
        let paths = paths.filter { !$0.hasPrefix("https://") }
        guard !paths.isEmpty else { return urls }
        
        let results = try await makeRequest { try await client.storage.from(bucket).createSignedURLs(paths: paths, expiresIn: 3600) }
        for case .success(let path, let url) in results { urls[path] = url }
        return urls
    }
}
