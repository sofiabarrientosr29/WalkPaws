import Foundation
import Supabase

class DogRequest
{
    static let shared = DogRequest()
    private let client = SupabaseManager.shared.client
    
    func getDogs(shelterId: UUID) async throws -> [Dog]
    {
        let dogs: [Dog] = try await client
            .from("dogs")
            .select()
            .eq("shelter_id", value: shelterId.uuidString)
            .order("name")
            .execute()
            .value
        
        // Primero los que pueden salir a pasear.
        return dogs.filter(\.canWalk) + dogs.filter { !$0.canWalk }
    }
    
    /// Los que llevan más tiempo sin pasear.
    func getWaitingDogs() async throws -> [Dog]
    {
        let dogs: [Dog] = try await client
            .from("dogs")
            .select("*, shelter:shelters(*)")
            .eq("status", value: "available")
            .order("last_walk_at", ascending: true, nullsFirst: true)
            .order("name")
            .limit(10)
            .execute()
            .value
        
        return dogs.filter(\.canWalk)
    }
}
