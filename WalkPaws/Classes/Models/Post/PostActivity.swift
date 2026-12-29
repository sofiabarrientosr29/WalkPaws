import Foundation

/// Me gusta o comentario de otra persona en una publicación propia.
struct PostActivity
{
    var postId = UUID()
    var userId = UUID()
    var createdAt = Date.now
    var body: String?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> PostActivity
    {
        var activity = PostActivity()
        
        activity.postId = UUID(params["post_id"] as? String) ?? activity.postId
        activity.userId = UUID(params["user_id"] as? String) ?? activity.userId
        activity.createdAt = (params["created_at"] as? String)?.toDate() ?? activity.createdAt
        activity.body = params["body"] as? String
        
        return activity
    }
    
    static func mappingArray(_ params: [Params]) -> [PostActivity]
    {
        params.map { PostActivity.mapping($0) }
    }
}
