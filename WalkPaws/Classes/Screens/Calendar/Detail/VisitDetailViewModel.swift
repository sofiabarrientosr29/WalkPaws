import Combine
import Foundation

class VisitDetailViewModel: BaseViewModel
{
    @Published var state = VisitDetailState()
    
    let request = VisitRequest()
    
    
    // MARK: - Init
    init(visit: Visit)
    {
        super.init()
        state.initial = visit
    }
    
    
    // MARK: - Methods
    private func reply(_ accept: Bool)
    {
        run(leaves: false) { [self] in try await request.answer(state.visit.id, accept: accept, message: state.answer.trimmed) }
    }
    
    private func run(leaves: Bool, _ action: @escaping () async throws -> Void)
    {
        guard !state.isWorking else { return }
        state.isWorking = true
        
        Task
        {
            defer { state.isWorking = false }
            
            do
            {
                try await action()
                await VisitManager.shared.load()
                if leaves { pop() }
            }
            catch
            {
                showError(error, title: .couldntSave)
                await VisitManager.shared.load()
            }
        }
    }
    
    func accept()
    {
        reply(true)
    }
    
    func confirmReject()
    {
        let isPending = state.visit.status == .pending
        
        showAlert(.confirm(.declineVisitQuestion, message: .shownInCalendar, accept: isPending ? .decline : .callOffVisit, isDestructive: true)
        {
            self.reply(false)
        })
    }
    
    func confirmCancel()
    {
        showAlert(.confirm(.cancelVisitQuestion, message: .shelterSeesCancellation, accept: .cancelVisit, isDestructive: true)
        {
            self.run(leaves: true) { [self] in try await request.cancel(state.visit.id) }
        })
    }
}
