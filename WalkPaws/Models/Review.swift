import Foundation

/// Reseña de un refugio o de un perro.
nonisolated struct Review: Decodable, Identifiable
{
    let id: UUID
    let user_id: UUID
    let rating: Int
    let comment: String?
    let created_at: Date?
}

nonisolated struct ShelterRating: Decodable
{
    let shelter_id: UUID
    let rating: Double
}
