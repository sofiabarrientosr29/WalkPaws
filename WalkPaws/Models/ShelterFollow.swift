import Foundation

nonisolated struct ShelterFollow: Decodable
{
    let user_id: UUID
    let shelter_id: UUID
}
