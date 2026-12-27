import CoreLocation
import Foundation
import Supabase

class WalkRequest
{
    static let shared = WalkRequest()
    private let client = SupabaseManager.shared.client
    
    func getActiveWalk() async throws -> ActiveWalk?
    {
        let userId = try await client.auth.user().id
        
        let walks: [ActiveWalk] = try await client
            .from("walks")
            .select("id, started_at, dog:dogs(*), shelter:shelters(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("status", value: "active")
            .execute()
            .value
        
        return walks.first
    }
    
    func getCompletedWalks(dogId: UUID? = nil) async throws -> [Walk]
    {
        let userId = try await client.auth.user().id
        
        var query = client
            .from("walks")
            .select("id, started_at, ended_at, distance_m, points, dog:dogs(*), shelter:shelters(*)")
            .eq("user_id", value: userId.uuidString)
            .eq("status", value: "completed")
        
        if let dogId { query = query.eq("dog_id", value: dogId.uuidString) }
        
        return try await query.order("started_at", ascending: false).execute().value
    }
    
    // Supabase comprueba la distancia al refugio, la hora y los puntos.
    func start(dogId: UUID, at location: CLLocationCoordinate2D) async throws
    {
        try await client.rpc("start_walk", params: [
            "p_dog_id": AnyJSON.string(dogId.uuidString),
            "p_latitude": .double(location.latitude),
            "p_longitude": .double(location.longitude)
        ])
        .execute()
    }
    
    func finish(_ walkId: UUID, at location: CLLocationCoordinate2D, meters: Double) async throws -> Walk
    {
        try await client.rpc("finish_walk", params: [
            "p_walk_id": AnyJSON.string(walkId.uuidString),
            "p_latitude": .double(location.latitude),
            "p_longitude": .double(location.longitude),
            "p_distance_m": .integer(Int(meters))
        ])
        .execute()
        .value
    }
    
    func cancel(_ walkId: UUID) async throws
    {
        try await client.rpc("cancel_walk", params: ["p_walk_id": walkId.uuidString]).execute()
    }
}
