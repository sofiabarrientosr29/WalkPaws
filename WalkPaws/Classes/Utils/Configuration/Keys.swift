import Foundation

/// Nombres con los que se guardan cosas en este iPhone.
enum Keys
{
    static let languages = "AppleLanguages"
    static let walkProgress = "walk_progress"
    
    static func accountKind(_ userId: UUID) -> String { "account_kind_\(userId.uuidString)" }
    static func noticesRead(_ userId: UUID) -> String { "notices.read.\(userId)" }
    static func noticesSeen(_ userId: UUID) -> String { "notices.seen.\(userId)" }
}
