import Foundation

/// Si el perro puede salir a pasear.
enum DogStatus: String, CaseIterable
{
    case available
    case recovering
    case notWalkable = "not_walkable"
    
    
    // MARK: - Init
    static func from(_ id: String?) -> DogStatus
    {
        id.flatMap(DogStatus.init) ?? .notWalkable
    }
    
    
    // MARK: - Texts
    var title: LocalizedStringResource
    {
        switch self
        {
        case .available: .available
        case .recovering: .recovering
        case .notWalkable: .cantBeWalked
        }
    }
}
