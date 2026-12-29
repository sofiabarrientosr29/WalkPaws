import Combine
import Foundation

class ActiveWalkViewModel: BaseViewModel
{
    @Published var state = ActiveWalkState()
    
    
    // MARK: - Init
    init(walk: ActiveWalk)
    {
        super.init()
        state.walk = walk
    }
    
    
    // MARK: - Methods
    func confirmFinish()
    {
        showAlert(.confirm(.finishWalkQuestion, message: .leaveDogAtShelter(state.walk.dog.name), accept: .finish, cancel: .keepWalking)
        {
            Task { await WalkManager.shared.finish() }
        })
    }
    
    func confirmCancel()
    {
        showAlert(.confirm(.cancelWalkQuestion, message: .noPointsEarned, accept: .cancelWalk, cancel: .keepWalking, isDestructive: true)
        {
            Task { await WalkManager.shared.cancel() }
        })
    }
}
