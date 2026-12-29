import Foundation

/// Filtros de "Mis perros" en la cuenta de refugio.
enum ManagedDogFilter: CaseIterable
{
    case all, waiting, operation, resting
    
    var title: LocalizedStringResource
    {
        switch self
        {
        case .all: .all
        case .waiting: .needAWalk
        case .operation: .withAnOperation
        case .resting: .notWalking
        }
    }
}
