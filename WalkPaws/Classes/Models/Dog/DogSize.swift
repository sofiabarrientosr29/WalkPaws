import Foundation

/// Tamaño del perro.
enum DogSize: String, CaseIterable
{
    case small
    case medium
    case large
    
    
    // MARK: - Init
    static func from(_ id: String?) -> DogSize
    {
        id.flatMap(DogSize.init) ?? .medium
    }
    
    
    // MARK: - Texts
    var title: LocalizedStringResource
    {
        switch self
        {
        case .small: .sizeSmall
        case .medium: .sizeMedium
        case .large: .sizeLarge
        }
    }
}
