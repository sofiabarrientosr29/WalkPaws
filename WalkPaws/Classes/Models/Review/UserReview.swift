import Foundation

/// Reseña vista desde el perfil de quien la escribe: es de un perro o de un refugio.
struct UserReview: Identifiable
{
    var id = UUID()
    var rating = 0
    var comment: String?
    var createdAt: Date?
    var dog: Dog?
    var shelter: Shelter?
    
    
    // MARK: - Mapping
    static func mapping(_ params: Params) -> UserReview
    {
        var review = UserReview()
        
        review.id = UUID(params["id"] as? String) ?? review.id
        review.rating = params["rating"] as? Int ?? 0
        review.comment = params["comment"] as? String
        review.createdAt = (params["created_at"] as? String)?.toDate()
        review.dog = (params["dog"] as? Params).map { Dog.mapping($0) }
        review.shelter = (params["shelter"] as? Params).map { Shelter.mapping($0) }
        
        return review
    }
    
    static func mappingArray(_ params: [Params]) -> [UserReview]
    {
        params.map { UserReview.mapping($0) }
    }
    
    
    // MARK: - Others
    var subject: String { dog?.name ?? shelter?.name ?? "" }
}
