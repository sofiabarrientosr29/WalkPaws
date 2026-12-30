import Combine
import Foundation

class FollowListViewModel: BaseViewModel
{
    @Published var state = FollowListState()
    
    let request = AccountRequest()
    private let userId: UUID
    
    
    // MARK: - Init
    init(userId: UUID, kind: FollowKind)
    {
        self.userId = userId
        super.init()
        state.kind = kind
    }
    
    
    // MARK: - Methods
    func load() async
    {
        do
        {
            state.accounts = try await request.getAccounts(request.getFollowIds(userId, kind: state.kind))
            state.hasError = false
        }
        catch
        {
            guard !Task.isCancelled else { return }
            state.hasError = state.accounts == nil
        }
    }
}
