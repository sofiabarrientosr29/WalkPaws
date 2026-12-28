import Foundation
import Supabase

class PostRequest
{
    static let shared = PostRequest()
    static let maxMedia = 10
    static let maxVideos = 3
    
    private let client = SupabaseManager.shared.client
    
    /// Con `userIds` solo devuelve las publicaciones de esas personas.
    func getPosts(userIds: [UUID]? = nil, from start: Int, count: Int) async throws -> [Post]
    {
        if let userIds, userIds.isEmpty { return [] }
        
        var query = client
            .from("posts")
            .select("id, user_id, title, description, photo_paths, distance_m, duration_s, route, created_at, dog:dogs(*), shelter:shelters(*), likes:post_likes(count), comments:post_comments(count)")
        
        if let userIds { query = query.in("user_id", values: userIds.map(\.uuidString)) }
        
        return try await query
            .order("created_at", ascending: false)
            .range(from: start, to: start + count - 1)
            .execute()
            .value
    }
    
    func publish(title: String, description: String?, media: [PostMedia], walkId: UUID?) async throws
    {
        let userId = try await client.auth.user().id
        let bucket = client.storage.from("posts")
        var paths: [String] = []
        
        do
        {
            for item in media
            {
                let path = "\(userId.uuidString)/\(UUID().uuidString).\(item.fileExtension)".lowercased()
                try await bucket.upload(path, data: item.data, options: FileOptions(contentType: item.contentType))
                paths.append(path)
            }
            
            try await client
                .from("posts")
                .insert([
                    "title": AnyJSON.string(title),
                    "description": description.map(AnyJSON.string) ?? .null,
                    "photo_paths": .array(paths.map(AnyJSON.string)),
                    "walk_id": walkId.map { .string($0.uuidString) } ?? .null
                ])
                .execute()
        }
        catch
        {
            if !paths.isEmpty { _ = try? await bucket.remove(paths: paths) }
            throw error
        }
    }
    
    func delete(_ post: Post) async throws
    {
        try await client.from("posts").delete().eq("id", value: post.id.uuidString).execute()
        
        if !post.photo_paths.isEmpty { _ = try? await client.storage.from("posts").remove(paths: post.photo_paths) }
    }
    
    // MARK: - Likes
    /// De estas publicaciones, las que me gustan.
    func getLikedIds(_ postIds: [UUID]) async throws -> Set<UUID>
    {
        struct Row: Decodable { let post_id: UUID }
        guard !postIds.isEmpty else { return [] }
        
        let userId = try await client.auth.user().id
        
        let rows: [Row] = try await client
            .from("post_likes")
            .select("post_id")
            .eq("user_id", value: userId.uuidString)
            .in("post_id", values: postIds.map(\.uuidString))
            .execute()
            .value
        
        return Set(rows.map(\.post_id))
    }
    
    func setLike(_ isLiked: Bool, postId: UUID) async throws
    {
        if isLiked { try await client.from("post_likes").insert(["post_id": postId.uuidString], returning: .minimal).execute() }
        else
        {
            let userId = try await client.auth.user().id
            try await client.from("post_likes").delete().eq("post_id", value: postId.uuidString).eq("user_id", value: userId.uuidString).execute()
        }
    }
    
    /// Me gusta o comentarios de otras personas en estas publicaciones, para los avisos.
    func getActivity(_ table: String, postIds: [UUID], except userId: UUID) async throws -> [PostActivity]
    {
        guard !postIds.isEmpty else { return [] }
        
        return try await client
            .from(table)
            .select(table == "post_comments" ? "post_id, user_id, created_at, body" : "post_id, user_id, created_at")
            .in("post_id", values: postIds.map(\.uuidString))
            .neq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .limit(200)
            .execute()
            .value
    }
    
    // MARK: - Comments
    func getComments(_ postId: UUID) async throws -> [PostComment]
    {
        try await client
            .from("post_comments")
            .select("id, user_id, body, created_at")
            .eq("post_id", value: postId.uuidString)
            .order("created_at")
            .execute()
            .value
    }
    
    func addComment(_ body: String, postId: UUID) async throws
    {
        try await client.from("post_comments").insert(["post_id": postId.uuidString, "body": body], returning: .minimal).execute()
    }
    
    func deleteComment(_ id: UUID) async throws
    {
        try await client.from("post_comments").delete().eq("id", value: id.uuidString).execute()
    }
    
    // MARK: - Photos and videos
    // Las fotos y los vídeos son privados: cada uno se ve con un enlace que caduca en una hora.
    func getPhotoURLs(_ paths: [String]) async throws -> [String: URL] { try await signedURLs(paths, bucket: "posts") }
    func getAvatarURLs(_ paths: [String]) async throws -> [String: URL] { try await signedURLs(paths, bucket: "avatars") }
    
    private func signedURLs(_ paths: [String], bucket: String) async throws -> [String: URL]
    {
        // Los datos de ejemplo usan fotos de Unsplash, que ya son un enlace.
        let samples = paths.filter { $0.hasPrefix("https://images.unsplash.com/") }
        var urls = Dictionary(samples.compactMap { path in URL(string: path).map { (path, $0) } }) { $1 }
        
        let paths = paths.filter { !$0.hasPrefix("https://") }
        guard !paths.isEmpty else { return urls }
        
        for case .success(let path, let url) in try await client.storage.from(bucket).createSignedURLs(paths: paths, expiresIn: 3600) { urls[path] = url }
        return urls
    }
}
