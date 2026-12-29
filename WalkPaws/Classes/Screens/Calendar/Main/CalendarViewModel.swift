import Combine
import SwiftUI

class CalendarViewModel: BaseViewModel
{
    @Published var state = CalendarState()
    
    
    // MARK: - Init
    init(day: Date = .now)
    {
        super.init()
        state.day = Calendar.current.startOfDay(for: day)
    }
    
    
    // MARK: - Methods
    func load() async
    {
        await VisitManager.shared.load()
    }
    
    func select(_ date: Date)
    {
        withAnimation(.snappy) { state.day = Calendar.current.startOfDay(for: date) }
    }
    
    func propose()
    {
        push(VisitEditorScreen(day: state.day))
    }
}
