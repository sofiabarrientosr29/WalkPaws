import Foundation

/// Publicación de Social. Los datos del paseo los copia Supabase del paseo real.
struct Post: Identifiable
{
    var id = UUID()
    var userId = UUID()
    var title = ""
    var description: String?
    var photoPaths: [String] = []
    var distance: Int?
    var duration: Int?
    var route: [[Double]]?
    var createdAt = Date.now
    var dog: Dog?
    var shelter: Shelter?
    var likesCount = 0
    var commentsCount = 0
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Post
    {
        var post = Post()
        
        post.id = UUID(params["id"] as? String) ?? post.id
        post.userId = UUID(params["user_id"] as? String) ?? post.userId
        post.title = params["title"] as? String ?? ""
        post.description = params["description"] as? String
        post.photoPaths = params["photo_paths"] as? [String] ?? []
        post.distance = params["distance_m"] as? Int
        post.duration = params["duration_s"] as? Int
        post.route = params["route"] as? [[Double]]
        post.createdAt = (params["created_at"] as? String)?.toDate() ?? post.createdAt
        post.dog = (params["dog"] as? Params).map { Dog.mapping($0) }
        post.shelter = (params["shelter"] as? Params).map { Shelter.mapping($0) }
        post.likesCount = total(params["likes"])
        post.commentsCount = total(params["comments"])
        
        return post
    }
    
    static func mappingArray(_ params: [Params]) -> [Post]
    {
        params.map { Post.mapping($0) }
    }
    
    
    // MARK: - Others
    /// Supabase devuelve los totales dentro de una lista: [{"count": 3}].
    private static func total(_ value: Any?) -> Int
    {
        (value as? [Params])?.first?["count"] as? Int ?? 0
    }
}
