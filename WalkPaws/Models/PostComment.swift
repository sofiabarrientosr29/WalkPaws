import Foundation

nonisolated struct PostComment: Decodable, Identifiable
{
    let id: UUID
    let user_id: UUID
    let body: String
    let created_at: Date
}
