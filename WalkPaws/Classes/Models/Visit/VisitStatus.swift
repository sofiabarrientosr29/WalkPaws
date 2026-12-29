import Foundation

/// Estado de una visita. La responde el refugio.
enum VisitStatus: String, CaseIterable
{
    case pending
    case accepted
    case rejected
    case cancelled
    
    
    // MARK: - Init
    static func from(_ id: String?) -> VisitStatus
    {
        id.flatMap(VisitStatus.init) ?? .pending
    }
}
