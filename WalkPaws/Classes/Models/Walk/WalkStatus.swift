import Foundation

/// Estado de un paseo.
enum WalkStatus: String, CaseIterable
{
    case active
    case completed
    case cancelled
    
    
    // MARK: - Init
    static func from(_ id: String?) -> WalkStatus
    {
        id.flatMap(WalkStatus.init) ?? .cancelled
    }
}
