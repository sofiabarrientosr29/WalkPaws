import Combine
import SwiftUI

class ShelterAgendaViewModel: BaseViewModel
{
    @Published var state = ShelterAgendaState()
    
    
    // MARK: - Methods
    func load() async
    {
        async let calendar: Void = VisitManager.shared.load()
        await ShelterManager.shared.load()
        await calendar
    }
    
    func select(_ date: Date, week: Bool)
    {
        withAnimation(.snappy)
        {
            state.day = Calendar.current.startOfDay(for: date)
            state.showsWeek = week
        }
    }
}
