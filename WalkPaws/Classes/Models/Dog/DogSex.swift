import Foundation

/// Sexo del perro.
enum DogSex: String, CaseIterable
{
    case male
    case female
    
    
    // MARK: - Init
    static func from(_ id: String?) -> DogSex
    {
        id.flatMap(DogSex.init) ?? .male
    }
    
    
    // MARK: - Texts
    var title: LocalizedStringResource
    {
        switch self
        {
        case .male: .male
        case .female: .female
        }
    }
}
