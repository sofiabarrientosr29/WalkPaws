import CoreLocation
import Foundation
import Supabase

class WalkRequest: Request
{
    static let path = "walks"
    
    
    // MARK: - Methods
    func getActiveWalk() async throws -> ActiveWalk?
    {
        let userId = try await getUserId()
        
        let params = try await getArray(client
            .from(Self.path)
            .select("id, started_at, dog:dogs(*), shelter:shelters(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("status", value: "active"))
        
        let walks = ActiveWalk.mappingArray(params)
        
        return walks.first
    }
    
    func getCompletedWalks(dogId: UUID? = nil) async throws -> [Walk]
    {
        let userId = try await getUserId()
        
        var query = client
            .from(Self.path)
            .select("id, started_at, ended_at, distance_m, points, dog:dogs(*), shelter:shelters(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("status", value: "completed")
        
        if let dogId { query = query.eq("dog_id", value: dogId.uuidString) }
        
        return Walk.mappingArray(try await getArray(query.order("started_at", ascending: false)))
    }
    
    /// Supabase solo los devuelve si esa persona los ha hecho públicos.
    func getPublicWalks(of userId: UUID) async throws -> [Walk]
    {
        Walk.mappingArray(try await getArray(client.rpc("get_public_walks", params: ["p_user_id": userId.uuidString])))
    }
    
    // Supabase comprueba la distancia al refugio, la hora y los puntos.
    func start(dogId: UUID, at location: CLLocationCoordinate2D) async throws
    {
        try await makeRequest(client.rpc("start_walk", params: [
            "p_dog_id": AnyJSON.string(dogId.uuidString),
            "p_latitude": .double(location.latitude),
            "p_longitude": .double(location.longitude)
        ]))
    }
    
    func finish(_ walkId: UUID, at location: CLLocationCoordinate2D, meters: Double) async throws -> Walk
    {
        let params = try await getObject(client.rpc("finish_walk", params: [
            "p_walk_id": AnyJSON.string(walkId.uuidString),
            "p_latitude": .double(location.latitude),
            "p_longitude": .double(location.longitude),
            "p_distance_m": .integer(Int(meters))
        ]))
        
        return Walk.mapping(params)
    }
    
    /// Se guarda aparte: si falla, el paseo y sus puntos ya están a salvo.
    func saveRoute(_ route: [[Double]], walkId: UUID) async throws
    {
        try await makeRequest(client.rpc("save_walk_route", params: [
            "p_walk_id": AnyJSON.string(walkId.uuidString),
            "p_route": .array(route.map { .array($0.map(AnyJSON.double)) })
        ]))
    }
    
    func getRoute(_ walkId: UUID) async throws -> [[Double]]
    {
        let params = try await getObject(client
            .from(Self.path)
            .select("route")
            .eq("id", value: walkId.uuidString)
            .single())
        
        return params["route"] as? [[Double]] ?? []
    }
    
    func cancel(_ walkId: UUID) async throws
    {
        try await makeRequest(client.rpc("cancel_walk", params: ["p_walk_id": walkId.uuidString]))
    }
}
