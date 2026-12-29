import Combine
import Foundation

@MainActor
class VisitDetailState: ObservableObject
{
    @Published var initial = Visit()
    @Published var answer = ""
    @Published var isWorking = false
    
    let store = VisitManager.shared
    
    
    // MARK: - Others
    var visit: Visit { store.visits.first { $0.id == initial.id } ?? initial }
    
    var visitor: PublicProfile? { store.visitors[visit.userId] }
}
