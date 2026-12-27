import Foundation

nonisolated struct PointDonation: Decodable, Identifiable
{
    let id: UUID
    let points: Int
    let created_at: Date
    
    /// Incluye su refugio.
    let dog: Dog?
}
