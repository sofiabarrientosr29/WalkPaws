import Foundation

/// Reseña de un refugio o de un perro.
struct Review: Identifiable
{
    var id = UUID()
    var userId = UUID()
    var rating = 0
    var comment: String?
    var createdAt: Date?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> Review
    {
        var review = Review()
        
        review.id = UUID(params["id"] as? String) ?? review.id
        review.userId = UUID(params["user_id"] as? String) ?? review.userId
        review.rating = params["rating"] as? Int ?? 0
        review.comment = params["comment"] as? String
        review.createdAt = (params["created_at"] as? String)?.toDate()
        
        return review
    }
    
    static func mappingArray(_ params: [Params]) -> [Review]
    {
        params.map { Review.mapping($0) }
    }
}
