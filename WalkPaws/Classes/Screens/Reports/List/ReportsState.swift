import Combine
import Foundation

class ReportsState: ObservableObject
{
    /// `nil` mientras carga.
    @Published var reports: [UserReport]?
    @Published var accounts: [UUID: Account] = [:]
    @Published var showsReviewed = false
    @Published var hasError = false
    
    
    // MARK: - Others
    var visible: [UserReport] { (reports ?? []).filter { ($0.status != .pending) == showsReviewed } }
}
