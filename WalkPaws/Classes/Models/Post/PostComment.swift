import Foundation

/// Comentario de una publicación.
struct PostComment: Identifiable
{
    var id = UUID()
    var userId = UUID()
    var body = ""
    var createdAt = Date.now
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> PostComment
    {
        var comment = PostComment()
        
        comment.id = UUID(params["id"] as? String) ?? comment.id
        comment.userId = UUID(params["user_id"] as? String) ?? comment.userId
        comment.body = params["body"] as? String ?? ""
        comment.createdAt = (params["created_at"] as? String)?.toDate() ?? comment.createdAt
        
        return comment
    }
    
    static func mappingArray(_ params: [Params]) -> [PostComment]
    {
        params.map { PostComment.mapping($0) }
    }
}
