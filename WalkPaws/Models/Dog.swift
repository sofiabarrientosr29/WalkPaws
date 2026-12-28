import Foundation

nonisolated struct Dog: Decodable, Identifiable
{
    enum Sex: String, Decodable, CaseIterable { case male, female }
    enum Size: String, Decodable, CaseIterable { case small, medium, large }
    enum Energy: String, Decodable, CaseIterable { case low, medium, high }
    enum Coat: String, Decodable, CaseIterable { case golden, brown, black, white, grey }
    enum Status: String, Decodable, CaseIterable { case available, recovering, not_walkable }
    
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
    let operation_title: String?
    let operation_cost: Int?
    let operation_raised: Int
    let operation_collected_at: Date?
    /// Los que ya no están en el refugio solo se ven en el historial.
    let archived_at: Date?
    
    /// Solo viene cuando se pide junto al perro.
    let shelter: Shelter?
    
    /// Un paseo abandonado deja de contar a las 6 horas, igual que en Supabase.
    var isWalking: Bool
    {
        guard let walking_since else { return false }
        return Date.now.timeIntervalSince(walking_since) < 6 * 3600
    }
    
    /// Lo que falta para pagar su operación. Un punto cuenta como un euro.
    var operationLeft: Int? { operation_cost.map { max(0, $0 - operation_raised) } }
    
    var canWalk: Bool { status == .available && !isWalking }
}

// MARK: - Textos
@MainActor
extension Dog
{
    var statusText: String
    {
        isWalking && status == .available ? tr("De paseo") : status.title
    }
    
    var sexText: String { sex.title }
    var sizeText: String { size.title }
    var energyText: String { energy.title }
    
    private var birthday: Date?
    {
        birth_date.flatMap { try? Date($0, strategy: .iso8601.year().month().day()) }
    }
    
    var ageText: String?
    {
        guard let birthday else { return nil }
        
        let age = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
        let years = age.year ?? 0, months = max(age.month ?? 0, 0)
        
        if years > 0 { return years == 1 ? tr("1 año") : tr("\(years) años") }
        return months == 1 ? tr("1 mes") : tr("\(months) meses")
    }
    
    var birthdayText: String?
    {
        // La fecha se guarda sin hora; en UTC no cambia de día.
        birthday?.formatted(Date.FormatStyle(locale: AppLanguage.shared.locale, timeZone: .gmt).day().month(.wide))
    }
}

@MainActor
extension Dog.Sex
{
    var title: String { self == .male ? tr("Macho") : tr("Hembra") }
}

@MainActor
extension Dog.Size
{
    var title: String
    {
        switch self
        {
        case .small: tr("Pequeño")
        case .medium: tr("Mediano")
        case .large: tr("Grande")
        }
    }
}

@MainActor
extension Dog.Energy
{
    var title: String
    {
        switch self
        {
        case .low: tr("Baja")
        case .medium: tr("Media")
        case .high: tr("Alta")
        }
    }
}

@MainActor
extension Dog.Status
{
    var title: String
    {
        switch self
        {
        case .available: tr("Disponible")
        case .recovering: tr("Recuperándose")
        case .not_walkable: tr("No puede pasear")
        }
    }
}

@MainActor
extension Dog.Coat
{
    var title: String
    {
        switch self
        {
        case .golden: tr("Dorado")
        case .brown: tr("Marrón")
        case .black: tr("Negro")
        case .white: tr("Blanco")
        case .grey: tr("Gris")
        }
    }
}
