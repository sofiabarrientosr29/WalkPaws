import Foundation

/// Energía del perro.
enum DogEnergy: String, CaseIterable
{
    case low
    case medium
    case high
    
    
    // MARK: - Init
    static func from(_ id: String?) -> DogEnergy
    {
        id.flatMap(DogEnergy.init) ?? .medium
    }
    
    
    // MARK: - Texts
    var title: LocalizedStringResource
    {
        switch self
        {
        case .low: .energyLow
        case .medium: .energyMedium
        case .high: .energyHigh
        }
    }
}
