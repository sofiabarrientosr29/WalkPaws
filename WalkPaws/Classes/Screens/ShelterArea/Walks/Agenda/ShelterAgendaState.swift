import Combine
import Foundation

@MainActor
class ShelterAgendaState: ObservableObject
{
    @Published var day = Calendar.current.startOfDay(for: .now)
    @Published var showsWeek = false
    @Published var showsMonth = false
    @Published var showsAllPending = false
    
    let store = ShelterManager.shared
    let calendar = Calendar.current
    /// Visitas por aprobar que se ven antes de "Ver más".
    let shortCount = 2
    let visits = VisitManager.shared
    
    
    // MARK: - Others
    var today: Date { calendar.startOfDay(for: .now) }
    
    var shownDays: [Date] { showsWeek ? day.week : [day] }
    
    // MARK: - Datos
    func walks(on date: Date) -> [ShelterWalk] { store.walks.filter { calendar.isDate($0.startedAt, inSameDayAs: date) } }
}
