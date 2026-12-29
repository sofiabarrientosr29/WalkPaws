import Combine
import Foundation

@MainActor
class CalendarState: ObservableObject
{
    @Published var day = Calendar.current.startOfDay(for: .now)
    @Published var showsMonth = false
    
    let store = VisitManager.shared
    let calendar = Calendar.current
    
    
    // MARK: - Others
    var canPropose: Bool
    {
        guard let last = calendar.date(byAdding: .day, value: Constants.maxVisitDays, to: .now) else { return false }
        return day >= calendar.startOfDay(for: .now) && day <= last
    }
    
    // MARK: - Horario
    var visits: [Visit] { store.visits(on: day) }
    
    var others: [Visit] { store.upcoming.filter { !calendar.isDate($0.startsAt, inSameDayAs: day) } }
}
