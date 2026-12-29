import Combine
import Foundation

class HomeViewModel: BaseViewModel
{
    @Published var state = HomeState()
    
    
    // MARK: - Methods
    func load() async
    {
        async let calendar: Void = VisitManager.shared.load()
        await loadData()
        await calendar
    }
    
    func openCalendar(_ day: Date)
    {
        push(CalendarScreen(day: day))
    }
    
    private func loadData() async
    {
        async let profile = try? ProfileRequest().getMyProfile()
        async let points = try? PointsRequest().getBalance()
        async let walks = try? WalkRequest().getCompletedWalks()
        async let dogs = try? DogRequest().getWaitingDogs()
        async let operations = try? DogRequest().getOperationDogs()
        
        let result = await (profile, walks, dogs, points)
        guard !Task.isCancelled else { return }
        
        if let name = result.0?.firstName { state.firstName = name }
        if let list = result.1 { state.walks = list }
        if let balance = result.3 { state.points = balance }
        if let list = result.2 { state.dogs = list }
        if let list = await operations { state.operationDogs = list }
        
        state.hasError = result.2 == nil
        state.hasLoaded = true
    }
}
