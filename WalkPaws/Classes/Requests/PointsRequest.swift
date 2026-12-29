import Foundation
import Supabase

class PointsRequest: Request
{
    /// Puntos ganados paseando menos los donados.
    func getBalance() async throws -> Int
    {
        try await getValue(client.rpc("points_balance"))
    }
    
    func getDonations() async throws -> [PointDonation]
    {
        let userId = try await getUserId()
        
        let params = try await getArray(client
            .from("point_donations")
            .select("id, points, created_at, dog:dogs(*, shelter:shelters(*))")
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false))
        
        return PointDonation.mappingArray(params)
    }
    
    /// Devuelve el saldo que queda. Supabase comprueba que haya puntos suficientes.
    func donate(_ points: Int, to dogId: UUID) async throws -> Int
    {
        try await getValue(client.rpc("donate_points", params: [
            "p_dog_id": AnyJSON.string(dogId.uuidString),
            "p_points": .integer(points)
        ]))
    }
}
