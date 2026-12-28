import Foundation
import Supabase

/// Visitas del calendario. Supabase devuelve las propias o, a un refugio, las que le proponen.
class VisitRequest
{
    static let shared = VisitRequest()
    /// Con cuánta antelación se puede proponer, igual que en Supabase.
    static let maxDays = 60
    
    private let client = SupabaseManager.shared.client
    
    func getVisits() async throws -> [Visit]
    {
        try await client
            .from("shelter_visits")
            .select("id, user_id, status, starts_at, ends_at, note, answer, shelter:shelters(*), dog:dogs(*)")
            .gte("starts_at", value: Date.now.addingTimeInterval(-180 * 86400).ISO8601Format())
            .order("starts_at")
            .execute()
            .value
    }
    
    func request(shelterId: UUID, dogId: UUID?, from start: Date, to end: Date, note: String) async throws
    {
        try await client.rpc("request_visit", params: [
            "p_shelter_id": AnyJSON.string(shelterId.uuidString),
            "p_dog_id": dogId.map { .string($0.uuidString) } ?? .null,
            "p_starts_at": .string(start.ISO8601Format()),
            "p_ends_at": .string(end.ISO8601Format()),
            "p_note": .string(note)
        ])
        .execute()
    }
    
    func cancel(_ id: UUID) async throws
    {
        try await client.rpc("cancel_visit", params: ["p_visit_id": id.uuidString]).execute()
    }
    
    func answer(_ id: UUID, accept: Bool, message: String) async throws
    {
        try await client.rpc("answer_visit", params: [
            "p_visit_id": AnyJSON.string(id.uuidString),
            "p_accept": .bool(accept),
            "p_answer": .string(message)
        ])
        .execute()
    }
    
    static func message(for error: Error) -> String
    {
        switch (error as? PostgrestError)?.message
        {
        case "invalid_date": tr("Elige una hora que todavía no haya pasado.")
        case "dog_unavailable": tr("Ese perro ya no está disponible. Elige otro.")
        case "visit_overlap": tr("Ya tienes otra visita a esa hora.")
        case "too_many_visits": tr("Tienes 10 visitas abiertas. Espera a hacerlas o cancela alguna.")
        case "visit_closed": tr("Esta visita ya ha cambiado o ha empezado.")
        case "dog_busy": tr("Ese perro ya tiene otra visita confirmada a esa hora.")
        default: tr("Revisa tu conexión e inténtalo de nuevo.")
        }
    }
}
