import Foundation
import Supabase

/// Visitas del calendario. Supabase devuelve las propias o, a un refugio, las que le proponen.
class VisitRequest: Request
{
    static let path = "shelter_visits"
    
    
    // MARK: - Methods
    func getVisits() async throws -> [Visit]
    {
        let params = try await getArray(client
            .from(Self.path)
            .select("id, user_id, status, starts_at, ends_at, note, answer, shelter:shelters(*), dog:dogs(*)")
            .gte("starts_at", value: Date.now.addingTimeInterval(-180 * 86400).ISO8601Format())
            .order("starts_at"))
        
        return Visit.mappingArray(params)
    }
    
    func request(shelterId: UUID, dogId: UUID?, from start: Date, to end: Date, note: String) async throws
    {
        try await makeRequest(client.rpc("request_visit", params: [
            "p_shelter_id": AnyJSON.string(shelterId.uuidString),
            "p_dog_id": dogId.map { .string($0.uuidString) } ?? .null,
            "p_starts_at": .string(start.ISO8601Format()),
            "p_ends_at": .string(end.ISO8601Format()),
            "p_note": .string(note)
        ]))
    }
    
    func cancel(_ id: UUID) async throws
    {
        try await makeRequest(client.rpc("cancel_visit", params: ["p_visit_id": id.uuidString]))
    }
    
    func answer(_ id: UUID, accept: Bool, message: String) async throws
    {
        try await makeRequest(client.rpc("answer_visit", params: [
            "p_visit_id": AnyJSON.string(id.uuidString),
            "p_accept": .bool(accept),
            "p_answer": .string(message)
        ]))
    }
}
