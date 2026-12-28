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
            .is("archived_at", value: nil)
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
    
    func getDog(_ id: UUID) async throws -> Dog
    {
        try await client.from("dogs").select("*, shelter:shelters(*)").eq("id", value: id.uuidString).single().execute().value
    }
    
    /// Todos, para el buscador.
    func getAllDogs() async throws -> [Dog]
    {
        let dogs: [Dog] = try await client.from("dogs").select("*, shelter:shelters(*)").is("archived_at", value: nil).order("name").execute().value
        return dogs.filter(\.canWalk) + dogs.filter { !$0.canWalk }
    }
    
    /// Los que todavía no tienen pagada su operación, primero los que están más cerca.
    func getOperationDogs() async throws -> [Dog]
    {
        let dogs: [Dog] = try await client.from("dogs").select("*, shelter:shelters(*)").not("operation_cost", operator: .is, value: "null").is("archived_at", value: nil).execute().value
        return dogs.filter { ($0.operationLeft ?? 0) > 0 }.sorted { ($0.operationLeft ?? 0) < ($1.operationLeft ?? 0) }
    }
    
    // MARK: - Favorites
    // Supabase solo devuelve los favoritos propios.
    func getFavorites() async throws -> [Dog]
    {
        struct Row: Decodable { let dog: Dog }
        let rows: [Row] = try await client.from("dog_favorites").select("dog:dogs(*, shelter:shelters(*))").order("created_at", ascending: false).execute().value
        return rows.map(\.dog).filter { $0.archived_at == nil }
    }
    
    func isFavorite(_ id: UUID) async throws -> Bool
    {
        struct Row: Decodable { let dog_id: UUID }
        let rows: [Row] = try await client.from("dog_favorites").select("dog_id").eq("dog_id", value: id.uuidString).execute().value
        return !rows.isEmpty
    }
    
    func setFavorite(_ isFavorite: Bool, _ id: UUID) async throws
    {
        if isFavorite { try await client.from("dog_favorites").insert(["dog_id": id.uuidString], returning: .minimal).execute() }
        else
        {
            let userId = try await client.auth.user().id
            try await client.from("dog_favorites").delete().eq("dog_id", value: id.uuidString).eq("user_id", value: userId.uuidString).execute()
        }
    }
}
