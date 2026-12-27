import Foundation

nonisolated struct Dog: Decodable, Identifiable
{
    enum Sex: String, Decodable { case male, female }
    enum Size: String, Decodable { case small, medium, large }
    enum Energy: String, Decodable { case low, medium, high }
    enum Coat: String, Decodable { case golden, brown, black, white, grey }
    enum Status: String, Decodable { case available, recovering, not_walkable }
    
    let id: UUID
    let shelter_id: UUID
    let name: String
    let breed: String
    let sex: Sex
    let birth_date: String?
    let size: Size
    let energy: Energy
    let coat: Coat
    let personality: [String]
    let description: String?
    let walk_tips: String?
    let photo_urls: [String]
    let status: Status
    let status_note: String?
    let walks_count: Int
    let points_received: Int
    let last_walk_at: Date?
    let walking_since: Date?
    
    /// Solo viene cuando se pide junto al perro.
    let shelter: Shelter?
    
    /// Un paseo abandonado deja de contar a las 6 horas, igual que en Supabase.
    var isWalking: Bool
    {
        guard let walking_since else { return false }
        return Date.now.timeIntervalSince(walking_since) < 6 * 3600
    }
    
    var canWalk: Bool { status == .available && !isWalking }
    
    // MARK: - Textos
    var statusText: String
    {
        switch status
        {
        case .available: isWalking ? "De paseo" : "Disponible"
        case .recovering: "Recuperándose"
        case .not_walkable: "No puede pasear"
        }
    }
    
    var sexText: String { sex == .male ? "Macho" : "Hembra" }
    
    var sizeText: String
    {
        switch size
        {
        case .small: "Pequeño"
        case .medium: "Mediano"
        case .large: "Grande"
        }
    }
    
    var energyText: String
    {
        switch energy
        {
        case .low: "Baja"
        case .medium: "Media"
        case .high: "Alta"
        }
    }
    
    private var birthday: Date?
    {
        birth_date.flatMap { try? Date($0, strategy: .iso8601.year().month().day()) }
    }
    
    var ageText: String?
    {
        guard let birthday else { return nil }
        
        let age = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
        let years = age.year ?? 0, months = max(age.month ?? 0, 0)
        
        if years > 0 { return years == 1 ? "1 año" : "\(years) años" }
        return months == 1 ? "1 mes" : "\(months) meses"
    }
    
    var birthdayText: String?
    {
        // La fecha se guarda sin hora; en UTC no cambia de día.
        birthday?.formatted(Date.FormatStyle(locale: Locale(identifier: "es_ES"), timeZone: .gmt).day().month(.wide))
    }
}
