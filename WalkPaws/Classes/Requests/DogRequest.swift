import Foundation
import Supabase

class DogRequest: Request
{
    static let path = "dogs"
    
    
    // MARK: - Methods
    func getDogs(shelterId: UUID) async throws -> [Dog]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select()
            .eq("shelter_id", value: shelterId.uuidString)
            .is("archived_at", value: nil)
            .order("name"))
        
        let dogs = Dog.mappingArray(params)
        
        // Primero los que pueden salir a pasear.
        return dogs.filter(\.canWalk) + dogs.filter { !$0.canWalk }
    }
    
    /// Los que llevan más tiempo sin pasear.
    func getWaitingDogs() async throws -> [Dog]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select("*, shelter:shelters(*)")
            .eq("status", value: "available")
            .order("last_walk_at", ascending: true, nullsFirst: true)
            .order("name")
            .limit(10))
        
        let dogs = Dog.mappingArray(params)
        
        return dogs.filter(\.canWalk)
    }
    
    func getDog(_ id: UUID) async throws -> Dog
    {
        Dog.mapping(try await getObject(client.from(Self.path).select("*, shelter:shelters(*)").eq("id", value: id.uuidString).single()))
    }
    
    /// Todos, para el buscador.
    func getAllDogs() async throws -> [Dog]
    {
        let dogs = Dog.mappingArray(try await getArray(client.from(Self.path).select("*, shelter:shelters(*)").is("archived_at", value: nil).order("name")))
        return dogs.filter(\.canWalk) + dogs.filter { !$0.canWalk }
    }
    
    /// Los que todavía no tienen pagada su operación, primero los que están más cerca.
    func getOperationDogs() async throws -> [Dog]
    {
        let dogs = Dog.mappingArray(try await getArray(client.from(Self.path).select("*, shelter:shelters(*)").not("operation_cost", operator: .is, value: "null").is("archived_at", value: nil)))
        return dogs.filter { ($0.operationLeft ?? 0) > 0 }.sorted { ($0.operationLeft ?? 0) < ($1.operationLeft ?? 0) }
    }
    
    // MARK: - Favorites
    // Supabase solo devuelve los favoritos propios.
    func getFavorites() async throws -> [Dog]
    {
        let params = try await getArray(client.from("dog_favorites").select("dog:dogs(*, shelter:shelters(*))").order("created_at", ascending: false))
        return Dog.mappingArray(params.compactMap { $0["dog"] as? Params }).filter { $0.archivedAt == nil }
    }
    
    func isFavorite(_ id: UUID) async throws -> Bool
    {
        try await !getArray(client.from("dog_favorites").select("dog_id").eq("dog_id", value: id.uuidString)).isEmpty
    }
    
    func setFavorite(_ isFavorite: Bool, _ id: UUID) async throws
    {
        if isFavorite { try await makeRequest(client.from("dog_favorites").insert(["dog_id": id.uuidString], returning: .minimal)) }
        else
        {
            let userId = try await getUserId()
            try await makeRequest(client.from("dog_favorites").delete().eq("dog_id", value: id.uuidString).eq("user_id", value: userId.uuidString))
        }
    }
}
