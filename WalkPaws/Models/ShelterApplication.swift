import Foundation

/// Solicitud para abrir una cuenta de refugio. Se aprueba desde Supabase.
nonisolated struct ShelterApplication: Decodable
{
    enum Status: String, Decodable { case pending, approved, rejected, cancelled }
    
    let name: String
    let cif: String
    let address: String
    let city: String
    let latitude: Double
    let longitude: Double
    let phone: String
    let description: String?
    let status: Status
    /// Motivo, si se rechazó.
    let note: String?
    let created_at: Date
}
