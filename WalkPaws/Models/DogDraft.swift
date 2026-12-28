import Foundation
import Supabase

/// Datos del formulario de un perro mientras se edita.
struct DogDraft
{
    struct Photo: Identifiable
    {
        enum Source
        {
            case saved(String)
            case new(Data)
        }
        
        let id = UUID()
        let source: Source
    }
    
    static let maxPhotos = 8
    
    var photos: [Photo] = []
    var name = ""
    var breed = ""
    var sex = Dog.Sex.male
    var knowsBirthDate = false
    var birthDate = Date.now
    var size = Dog.Size.medium
    var energy = Dog.Energy.medium
    var coat = Dog.Coat.golden
    /// Separados por comas.
    var personality = ""
    var description = ""
    var walkTips = ""
    var status = Dog.Status.available
    var statusNote = ""
    var hasOperation = false
    var operationTitle = ""
    var operationCost = ""
    
    init(_ dog: Dog? = nil)
    {
        guard let dog else { return }
        
        photos = dog.photo_urls.map { Photo(source: .saved($0)) }
        name = dog.name
        breed = dog.breed
        sex = dog.sex
        size = dog.size
        energy = dog.energy
        coat = dog.coat
        personality = dog.personality.joined(separator: ", ")
        description = dog.description ?? ""
        walkTips = dog.walk_tips ?? ""
        status = dog.status
        statusNote = dog.status_note ?? ""
        
        if let date = dog.birth_date.flatMap({ try? Date($0, strategy: Self.dateStyle) })
        {
            knowsBirthDate = true
            birthDate = date
        }
        
        if let title = dog.operation_title, let cost = dog.operation_cost
        {
            hasOperation = true
            operationTitle = title
            operationCost = String(cost)
        }
    }
    
    var cost: Int? { Int(operationCost.trimmed) }
    
    var values: [String: AnyJSON]
    {
        func text(_ value: String) -> AnyJSON { value.trimmed.isEmpty ? .null : .string(value.trimmed) }
        
        let traits = personality.split(separator: ",").map { String($0).trimmed }.filter { !$0.isEmpty }.prefix(8)
        
        return [
            "name": .string(name.trimmed),
            "breed": .string(breed.trimmed),
            "sex": .string(sex.rawValue),
            "birth_date": knowsBirthDate ? .string(birthDate.formatted(Self.dateStyle)) : .null,
            "size": .string(size.rawValue),
            "energy": .string(energy.rawValue),
            "coat": .string(coat.rawValue),
            "personality": .array(traits.map(AnyJSON.string)),
            "description": text(description),
            "walk_tips": text(walkTips),
            "status": .string(status.rawValue),
            "status_note": status == .available ? .null : text(statusNote),
            "operation_title": hasOperation ? text(operationTitle) : .null,
            "operation_cost": hasOperation ? cost.map { .integer($0) } ?? .null : .null
        ]
    }
    
    /// La fecha se guarda sin hora; en UTC no cambia de día.
    private static let dateStyle = Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()
}
