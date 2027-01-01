import Foundation

struct Dog: Identifiable
{
  var id = UUID()
  var shelterId = UUID()
  var name = ""
  var breed = ""
  var sex = DogSex.male
  var birthDate: String?
  var size = DogSize.medium
  var energy = DogEnergy.medium
  var coat = DogCoat.golden
  var personality: [String] = []
  var description: String?
  var walkTips: String?
  var photoUrls: [String] = []
  var status = DogStatus.available
  var statusNote: String?
  var walksCount = 0
  var pointsReceived = 0
  var lastWalkAt: Date?
  var walkingSince: Date?
  var operationTitle: String?
  var operationCost: Int?
  var operationRaised = 0
  var operationCollectedAt: Date?
  /// Los que ya no están en el refugio solo se ven en el historial.
  var archivedAt: Date?
  
  /// Media de sus reseñas, si se piden junto al perro y tiene alguna.
  var rating: Double?
  
  /// Solo viene cuando se pide junto al perro.
  var shelter: Shelter?
  
  
  // MARK: - Mapping
  static func mapping(_ params: Params) -> Dog
  {
    var dog = Dog()
    
    dog.id = UUID(params["id"] as? String) ?? dog.id
    dog.shelterId = UUID(params["shelter_id"] as? String) ?? dog.shelterId
    dog.name = params["name"] as? String ?? ""
    dog.breed = params["breed"] as? String ?? ""
    dog.sex = DogSex.from(params["sex"] as? String)
    dog.birthDate = params["birth_date"] as? String
    dog.size = DogSize.from(params["size"] as? String)
    dog.energy = DogEnergy.from(params["energy"] as? String)
    dog.coat = DogCoat.from(params["coat"] as? String)
    dog.personality = params["personality"] as? [String] ?? []
    dog.description = params["description"] as? String
    dog.walkTips = params["walk_tips"] as? String
    dog.photoUrls = params["photo_urls"] as? [String] ?? []
    dog.status = DogStatus.from(params["status"] as? String)
    dog.statusNote = params["status_note"] as? String
    dog.walksCount = params["walks_count"] as? Int ?? 0
    dog.pointsReceived = params["points_received"] as? Int ?? 0
    dog.lastWalkAt = (params["last_walk_at"] as? String)?.toDate()
    dog.walkingSince = (params["walking_since"] as? String)?.toDate()
    dog.operationTitle = params["operation_title"] as? String
    dog.operationCost = params["operation_cost"] as? Int
    dog.operationRaised = params["operation_raised"] as? Int ?? 0
    dog.operationCollectedAt = (params["operation_collected_at"] as? String)?.toDate()
    dog.archivedAt = (params["archived_at"] as? String)?.toDate()
    let ratings = (params["reviews"] as? [Params] ?? []).compactMap { $0["rating"] as? Double ?? ($0["rating"] as? Int).map(Double.init) }
    dog.rating = ratings.isEmpty ? nil : ratings.reduce(0, +) / Double(ratings.count)
    dog.shelter = (params["shelter"] as? Params).map { Shelter.mapping($0) }
    
    return dog
  }
  
  static func mappingArray(_ params: [Params]) -> [Dog]
  {
    params.map { Dog.mapping($0) }
  }
  
  
  // MARK: - Others
  /// Un paseo abandonado deja de contar a las 6 horas, igual que en Supabase.
  var isWalking: Bool
  {
    guard let walkingSince else { return false }
    return Date.now.timeIntervalSince(walkingSince) < Constants.walkExpiration
  }
  
  /// Lo que falta para pagar su operación. Un punto cuenta como un euro.
  var operationLeft: Int? { operationCost.map { max(0, $0 - operationRaised) } }
  
  var canWalk: Bool { status == .available && !isWalking }
  
  
  // MARK: - Texts
  var statusText: LocalizedStringResource
  {
    isWalking && status == .available ? .outWalking : status.title
  }
  
  var sexText: LocalizedStringResource { sex.title }
  var sizeText: LocalizedStringResource { size.title }
  var energyText: LocalizedStringResource { energy.title }
  
  private var birthday: Date?
  {
    birthDate.flatMap { try? Date($0, strategy: .iso8601.year().month().day()) }
  }
  
  /// Años cumplidos, o nil si no se sabe cuándo nació.
  var years: Int? { birthday.flatMap { Calendar.current.dateComponents([.year], from: $0, to: .now).year } }
  
  var ageText: LocalizedStringResource?
  {
    guard let birthday else { return nil }
    
    let age = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
    let years = age.year ?? 0, months = max(age.month ?? 0, 0)
    
    if years > 0 { return years == 1 ? .oneYear : .yearsCount(years) }
    return months == 1 ? .oneMonth : .monthsCount(months)
  }
  
  var birthdayText: String?
  {
    // La fecha se guarda sin hora; en UTC no cambia de día.
    birthday?.formatted(Date.FormatStyle(locale: LanguageManager.shared.locale, timeZone: .gmt).day().month(.wide))
  }
  
  
  // MARK: - Walks
  /// Días que puede esperar entre paseos: cuanta más energía, menos.
  var daysBetweenWalks: Double
  {
    switch energy
    {
    case .high: 1
    case .medium: 2
    case .low: 3
    }
  }
  
  var needsWalk: Bool
  {
    guard canWalk else { return false }
    guard let lastWalkAt else { return true }
    return Date.now.timeIntervalSince(lastWalkAt) > daysBetweenWalks * 86400
  }
  
  var needText: LocalizedStringResource
  {
    if !canWalk { return statusText }
    return needsWalk ? .needsAWalk : .alreadyWalked
  }
  
  var lastWalkText: LocalizedStringResource
  {
    guard let lastWalkAt else { return .notWalkedYet }
    return .lastWalkOn(lastWalkAt.formatted(.relative(presentation: .named).locale(LanguageManager.shared.locale)))
  }
}
