import Foundation

/// Estado de la solicitud de un refugio.
enum ApplicationStatus: String, CaseIterable
{
    case pending
    case approved
    case rejected
    case cancelled
    
    
    // MARK: - Init
    static func from(_ id: String?) -> ApplicationStatus
    {
        id.flatMap(ApplicationStatus.init) ?? .pending
    }
}
