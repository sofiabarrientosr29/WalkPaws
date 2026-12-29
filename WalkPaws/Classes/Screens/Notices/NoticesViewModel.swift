import Combine
import SwiftUI

class NoticesViewModel: BaseViewModel
{
    @Published var state = NoticesState()
    
    
    // MARK: - Methods
    func load() async
    {
        async let calendar: Void = VisitManager.shared.load()
        async let shelter: Void? = AppSingleton.shared.isShelter ? ShelterManager.shared.load() : nil
        await NoticeManager.shared.load()
        _ = await (calendar, shelter)
        guard !Task.isCancelled else { return }
        
        state.fresh.formUnion(NoticeManager.shared.unread)
        NoticeManager.shared.markAllRead()
    }
    
    func onAppear() async
    {
        if !AppSingleton.shared.isShelter { state.canAskPermission = await ReminderManager.canAsk() }
        await load()
    }
    
    func askPermission()
    {
        Task
        {
            await ReminderManager.ask(for: VisitManager.shared.visits)
            withAnimation { state.canAskPermission = false }
        }
    }
    
    func open(_ notice: AppNotice)
    {
        switch notice.target
        {
        case .visit(let visit): openVisit(visit)
        case .post(let post): push(PostDetailScreen(post: post))
        case .dog(let dog, let shelter): openDog(dog, shelter)
        case .donations: openDonations()
        case .managedDog(let id): push(ManagedDogScreen(dogId: id))
        }
    }
}
