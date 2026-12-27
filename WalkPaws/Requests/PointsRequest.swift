import Foundation
import Supabase

class PointsRequest
{
    static let shared = PointsRequest()
    private let client = SupabaseManager.shared.client
    
    /// Puntos ganados paseando menos los donados.
    func getBalance() async throws -> Int
    {
        try await client.rpc("points_balance").execute().value
    }
    
    func getDonations() async throws -> [PointDonation]
    {
        let userId = try await client.auth.user().id
        
        return try await client
            .from("point_donations")
            .select("id, points, created_at, dog:dogs(*, shelter:shelters(*))")
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
    
    /// Devuelve el saldo que queda. Supabase comprueba que haya puntos suficientes.
    func donate(_ points: Int, to dogId: UUID) async throws -> Int
    {
        try await client.rpc("donate_points", params: [
            "p_dog_id": AnyJSON.string(dogId.uuidString),
            "p_points": .integer(points)
        ])
        .execute()
        .value
    }
}
