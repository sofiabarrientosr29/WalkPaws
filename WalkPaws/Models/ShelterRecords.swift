import Foundation

/// Paseo visto por el refugio, con quién lo hizo.
nonisolated struct ShelterWalk: Decodable, Identifiable
{
    enum Status: String, Decodable { case active, completed, cancelled }
    
    let id: UUID
    let user_id: UUID
    let dog_id: UUID
    let status: Status
    let started_at: Date
    let ended_at: Date?
    let distance_m: Int
    
    /// Un paseo sin terminar deja de contar a las 6 horas, igual que en Supabase.
    var isOngoing: Bool { status == .active && Date.now.timeIntervalSince(started_at) < 6 * 3600 }
    var duration: TimeInterval { max(0, (ended_at ?? .now).timeIntervalSince(started_at)) }
}

/// Puntos que ha recibido un perro. El refugio no ve quién los dio.
nonisolated struct ShelterDonation: Decodable, Identifiable
{
    let id: UUID
    let dog_id: UUID
    let points: Int
    let created_at: Date
}

/// Cobro ficticio de una operación. Después hay que entregar la factura.
nonisolated struct OperationPayout: Decodable, Identifiable
{
    let id: UUID
    let dog_id: UUID
    let title: String
    let amount: Int
    let collected_at: Date
    let invoice_due_at: Date
    let invoice_at: Date?
    
    var isPending: Bool { invoice_at == nil }
    var isOverdue: Bool { isPending && invoice_due_at < .now }
}
