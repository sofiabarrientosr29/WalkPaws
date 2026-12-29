import Foundation

/// Color del pelo, para el dibujo de los perros sin foto.
enum DogCoat: String, CaseIterable
{
    case golden
    case brown
    case black
    case white
    case grey
    
    
    // MARK: - Init
    static func from(_ id: String?) -> DogCoat
    {
        id.flatMap(DogCoat.init) ?? .golden
    }
    
    
    // MARK: - Texts
    var title: LocalizedStringResource
    {
        switch self
        {
        case .golden: .golden
        case .brown: .brown
        case .black: .black
        case .white: .white
        case .grey: .grey
        }
    }
}
