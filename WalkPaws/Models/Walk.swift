import Foundation

nonisolated struct Walk: Decodable, Identifiable
{
    let id: UUID
    let started_at: Date
    let ended_at: Date?
    let distance_m: Int
    let points: Int
    
    /// Solo vienen en el historial.
    let dog: Dog?
    let shelter: Shelter?
    
    var duration: TimeInterval
    {
        max(0, (ended_at ?? started_at).timeIntervalSince(started_at))
    }
}

nonisolated extension TimeInterval
{
    /// "45 s", "32 min" o "1 h 05 min".
    var durationText: String
    {
        let seconds = Int(self), minutes = seconds / 60
        
        if seconds < 60 { return "\(seconds) s" }
        if minutes < 60 { return "\(minutes) min" }
        return "\(minutes / 60) h \(String(format: "%02d", minutes % 60)) min"
    }
}

/// Paseo en curso, con el perro y el refugio al que hay que volver.
nonisolated struct ActiveWalk: Decodable, Identifiable
{
    let id: UUID
    let started_at: Date
    let dog: Dog
    let shelter: Shelter
}

nonisolated enum WalkRules
{
    /// Los mismos valores que comprueba Supabase en `start_walk` y `finish_walk`.
    static let radius = 200.0
    
    static func points(meters: Double) -> Int
    {
        min(100, Int(meters / 100))
    }
}
