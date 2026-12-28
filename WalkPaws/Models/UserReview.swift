import Foundation

/// Reseña vista desde el perfil de quien la escribe: es de un perro o de un refugio.
nonisolated struct UserReview: Decodable, Identifiable
{
    let id: UUID
    let rating: Int
    let comment: String?
    let created_at: Date?
    let dog: Dog?
    let shelter: Shelter?
    
    var subject: String { dog?.name ?? shelter?.name ?? "" }
}
